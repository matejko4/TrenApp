import 'package:flutter_test/flutter_test.dart';
import 'package:tren_app/services/reminder_service.dart';
import 'package:tren_app/services/training_service.dart';

// Pevné „teď“, aby testy nezávisely na tom, kdy se spustí.
final now = DateTime(2026, 11, 10, 12);
final tomorrowEvening = DateTime(2026, 11, 11, 17);

Training makeTraining({
  TrainingKind kind = TrainingKind.team,
  DateTime? startAt,
  List<String> assignedTo = const [],
  Map<String, TrainingResponse> responses = const {},
  String? place,
}) {
  return Training(
    id: 't1',
    kind: kind,
    title: 'Trénink',
    type: TrainingType.technique,
    startAt: startAt ?? tomorrowEvening,
    endAt: (startAt ?? tomorrowEvening).add(const Duration(minutes: 90)),
    place: place,
    assignedTo: assignedTo,
    responses: responses,
  );
}

/// Připomínky jedné akce týmu „SFC Opava“ pro hráče (nebo trenéra) „hrac“.
List<Reminder> remindersOf(Training training, {bool isCoach = false}) {
  return remindersFor(
    [
      TeamTraining(
        teamId: 'tym',
        teamName: 'SFC Opava',
        isCoach: isCoach,
        training: training,
      ),
    ],
    uid: 'hrac',
    now: now,
  );
}

List<ReminderKind> kindsOf(Training training, {bool isCoach = false}) =>
    remindersOf(training, isCoach: isCoach).map((r) => r.kind).toList();

void main() {
  group('Společná akce – hráč', () {
    test(
      'bez odpovědi: den předem připomene odpověď, hodinu předem začátek',
      () {
        expect(kindsOf(makeTraining()), [
          ReminderKind.noResponse,
          ReminderKind.soon,
        ]);
      },
    );

    test('po odpovědi BUDU už jen hodinu předem', () {
      final training = makeTraining(responses: {'hrac': TrainingResponse.yes});
      expect(kindsOf(training), [ReminderKind.soon]);
    });

    test('po odpovědi NEBUDU žádná připomínka', () {
      final training = makeTraining(responses: {'hrac': TrainingResponse.no});
      expect(kindsOf(training), isEmpty);
    });

    test('odpověď jiného hráče se nepočítá', () {
      final training = makeTraining(responses: {'jiny': TrainingResponse.yes});
      expect(kindsOf(training), contains(ReminderKind.noResponse));
    });
  });

  test('trenér dostane jen připomínku hodinu před společnou akcí', () {
    expect(kindsOf(makeTraining(), isCoach: true), [ReminderKind.soon]);
  });

  group('Individuální trénink', () {
    test('zadaný hráči: hodinu předem, dokud není splněný', () {
      final planned = makeTraining(
        kind: TrainingKind.individual,
        assignedTo: ['hrac'],
      );
      final done = makeTraining(
        kind: TrainingKind.individual,
        assignedTo: ['hrac'],
        responses: {'hrac': TrainingResponse.done},
      );
      expect(kindsOf(planned), [ReminderKind.soon]);
      expect(kindsOf(done), isEmpty);
    });

    test('zadaný jinému hráči: nic (trenér vidí všechny tréninky týmu)', () {
      final training = makeTraining(
        kind: TrainingKind.individual,
        assignedTo: ['jiny'],
      );
      expect(kindsOf(training, isCoach: true), isEmpty);
    });
  });

  test('časy: den a hodinu před začátkem, seřazené od nejbližší', () {
    final reminders = remindersOf(makeTraining());
    expect(reminders[0].at, DateTime(2026, 11, 10, 17));
    expect(reminders[1].at, DateTime(2026, 11, 11, 16));
  });

  test('připomínky, jejichž čas už uplynul, se vynechají', () {
    // Akce dnes ve 12:30 – den předem i hodinu předem je už pryč.
    final soon = makeTraining(startAt: DateTime(2026, 11, 10, 12, 30));
    expect(kindsOf(soon), isEmpty);

    // Akce dnes ve 20:00 – den předem je pryč, hodinu předem ještě ne.
    final evening = makeTraining(startAt: DateTime(2026, 11, 10, 20));
    expect(kindsOf(evening), [ReminderKind.soon]);
  });

  test('texty notifikací', () {
    final reminders = remindersOf(makeTraining(place: 'Hřiště Kylešovice'));
    expect(reminders[0].title, 'Zítra: Trénink');
    expect(
      reminders[0].body,
      'SFC Opava · 17:00 – přijdeš? Odpověz BUDU / NEBUDU.',
    );
    expect(reminders[1].title, 'Za hodinu: Trénink');
    expect(reminders[1].body, '17:00–18:30 · SFC Opava · Hřiště Kylešovice');
  });
}
