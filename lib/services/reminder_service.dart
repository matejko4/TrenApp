import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../utils/date_format.dart';
import 'training_service.dart';

/// Druh připomínky. Každý má v Androidu vlastní kanál notifikací, takže
/// si ho uživatel může v nastavení telefonu vypnout zvlášť.
enum ReminderKind {
  /// Hodinu před začátkem akce.
  soon('training_soon', 'Začátek akce', 'Hodinu před tréninkem nebo zápasem'),

  /// Den před společnou akcí, na kterou hráč ještě neodpověděl.
  noResponse(
    'training_no_response',
    'Chybějící odpověď',
    'Den před akcí, na kterou ještě nemáš odpověď BUDU / NEBUDU',
  );

  const ReminderKind(this.channelId, this.channelName, this.description);

  final String channelId;
  final String channelName;
  final String description;
}

/// Jedna připomínka – kdy a s jakým textem se notifikace zobrazí.
class Reminder {
  const Reminder({
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
  });

  final ReminderKind kind;
  final DateTime at;
  final String title;
  final String body;
}

/// Připomínky k akcím [items] ze všech týmů pro uživatele [uid]:
///  - hodinu před začátkem – společná akce (hráč jen když neodpověděl
///    NEBUDU) a individuální trénink zadaný uživateli (jen nesplněný),
///  - den před začátkem – společná akce, na kterou hráč ještě neodpověděl
///    BUDU / NEBUDU (trenér na akce neodpovídá, tuhle připomínku nedostane).
///
/// Připomínky, jejichž čas už je pryč ([now] a dřív), se vynechají.
/// Výsledek je seřazený od nejbližší připomínky.
List<Reminder> remindersFor(
  List<TeamTraining> items, {
  required String uid,
  required DateTime now,
}) {
  final reminders = <Reminder>[];
  for (final item in items) {
    final training = item.training;
    final isCoach = item.isCoach;
    final response = training.responses[uid];
    final start = training.startAt;

    final remindSoon = training.isTeam
        ? isCoach || response != TrainingResponse.no
        : training.assignedTo.contains(uid) &&
              response != TrainingResponse.done;
    if (remindSoon) {
      final place = training.place;
      reminders.add(
        Reminder(
          kind: ReminderKind.soon,
          at: start.subtract(const Duration(hours: 1)),
          title: 'Za hodinu: ${training.title}',
          body: [
            formatTimeRange(start, training.endAt),
            item.teamName,
            ?place,
          ].join(' · '),
        ),
      );
    }

    if (training.isTeam && !isCoach && response == null) {
      reminders.add(
        Reminder(
          kind: ReminderKind.noResponse,
          at: start.subtract(const Duration(days: 1)),
          title: 'Zítra: ${training.title}',
          body:
              '${item.teamName} · ${formatTime(start)} – přijdeš? '
              'Odpověz BUDU / NEBUDU.',
        ),
      );
    }
  }
  return reminders.where((reminder) => reminder.at.isAfter(now)).toList()
    ..sort((a, b) => a.at.compareTo(b.at));
}

/// Připomínky tréninků a zápasů jako notifikace v telefonu (jen Android).
///
/// Notifikace plánuje přímo telefon (lokální notifikace) – není potřeba
/// server ani push zprávy. Dokud je uživatel přihlášený, služba sleduje
/// jeho týmy a nadcházející akce v nich. Po každé změně (nová nebo
/// upravená akce, odpověď BUDU / NEBUDU, splnění, odchod z týmu) zruší
/// dosud naplánované připomínky a naplánuje je znovu podle aktuálních dat.
/// Android je potom zobrazí i se zavřenou aplikací a po restartu telefonu
/// je plugin naplánuje znovu.
///
/// Omezení: o akci, kterou trenér přidá, když má hráč aplikaci zavřenou,
/// se hráčův telefon dozví až při dalším otevření aplikace.
class ReminderService {
  ReminderService._();

  static final ReminderService instance = ReminderService._();

  /// Víc připomínek dopředu se neplánuje – Android má na počet
  /// naplánovaných budíků jedné aplikace limit (kolem 500).
  static const _maxReminders = 50;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  StreamSubscription<List<TeamTraining>>? _upcoming;

  /// Plánování běží postupně (jedno po druhém), aby se rušení a nové
  /// plánování dvou změn těsně po sobě nepromíchalo.
  Future<void> _work = Future.value();

  /// Spustí se jednou v main(). Na webu nedělá nic – tam aplikace
  /// připomínky neplánuje.
  Future<void> start() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        // Jednobarevná ikona v horní liště (res/drawable/ic_notification.xml).
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
    FirebaseAuth.instance.authStateChanges().listen(_onUserChanged);
  }

  void _onUserChanged(User? user) {
    _upcoming?.cancel();
    _upcoming = null;
    if (user == null) {
      // Po odhlášení (i po smazání účtu) se připomínky zruší, aby
      // nechodily dalšímu, kdo se na telefonu přihlásí.
      _enqueue(_plugin.cancelAll);
      return;
    }
    // Android 13+ se zeptá, jestli smí aplikace posílat notifikace –
    // jen poprvé, další volání odpověď systému jen vrátí.
    _android?.requestNotificationsPermission();
    // Stejné akce, jaké ukazuje obrazovka Oznámení. Po každé jejich změně
    // se připomínky naplánují znovu.
    _upcoming = TrainingService().streamMyUpcoming().listen((items) {
      final reminders = remindersFor(items, uid: user.uid, now: DateTime.now());
      _enqueue(() => _schedule(reminders.take(_maxReminders).toList()));
    }, onError: (Object _) {});
  }

  Future<void> _schedule(List<Reminder> reminders) async {
    await _plugin.cancelAllPendingNotifications();
    // Přesný čas (exact alarm) – nepřesný budík smí Android odložit až
    // o hodinu. Oprávnění je v AndroidManifest.xml (USE_EXACT_ALARM).
    final exact = await _android?.canScheduleExactNotifications() ?? false;
    for (final (id, reminder) in reminders.indexed) {
      // Mezitím už mohl čas připomínky uplynout.
      if (!reminder.at.isAfter(DateTime.now())) continue;
      await _plugin.zonedSchedule(
        id: id,
        // Okamžik připomínky v UTC – telefon ho zobrazí ve správný
        // místní čas, není potřeba znát časové pásmo uživatele.
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.UTC),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        title: reminder.title,
        body: reminder.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            reminder.kind.channelId,
            reminder.kind.channelName,
            channelDescription: reminder.kind.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    }
  }

  void _enqueue(Future<void> Function() task) {
    _work = _work.then((_) => task()).catchError((Object error) {
      debugPrint('Připomínky se nepodařilo naplánovat: $error');
    });
  }
}
