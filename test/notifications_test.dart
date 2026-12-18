import 'package:flutter_test/flutter_test.dart';
import 'package:tren_app/screens/notifications_screen.dart';
import 'package:tren_app/services/training_service.dart';

// Pevné „teď“: úterý 10. 11. ve 12:00.
final now = DateTime(2026, 11, 10, 12);

TeamTraining item(
  String id, {
  TrainingKind kind = TrainingKind.team,
  required DateTime startAt,
  DateTime? endAt,
  List<String> assignedTo = const [],
  Map<String, TrainingResponse> responses = const {},
  bool isCoach = false,
}) {
  return TeamTraining(
    teamId: 'tym',
    teamName: 'SFC Opava',
    isCoach: isCoach,
    training: Training(
      id: id,
      kind: kind,
      title: 'Trénink',
      type: TrainingType.technique,
      startAt: startAt,
      endAt: endAt,
      assignedTo: assignedTo,
      responses: responses,
    ),
  );
}

/// ID akcí v obou sekcích obrazovky Oznámení pro hráče „hrac“.
({List<String> unanswered, List<String> soon}) split(List<TeamTraining> items) {
  final (:unanswered, :soon) = splitNotifications(items, uid: 'hrac', now: now);
  return (
    unanswered: [for (final i in unanswered) i.training.id],
    soon: [for (final i in soon) i.training.id],
  );
}

void main() {
  test('akce bez odpovědi jsou nahoře, i když jsou za týden', () {
    final result = split([
      item('zitra', startAt: DateTime(2026, 11, 11, 17)),
      item('za-tyden', startAt: DateTime(2026, 11, 17, 17)),
    ]);
    expect(result.unanswered, ['zitra', 'za-tyden']);
    expect(result.soon, isEmpty);
  });

  test('zodpovězené akce jen dnes a zítra', () {
    const yes = {'hrac': TrainingResponse.yes};
    final result = split([
      item('dnes', startAt: DateTime(2026, 11, 10, 18), responses: yes),
      item('zitra', startAt: DateTime(2026, 11, 11, 23), responses: yes),
      item('pozitri', startAt: DateTime(2026, 11, 12, 8), responses: yes),
    ]);
    expect(result.unanswered, isEmpty);
    expect(result.soon, ['dnes', 'zitra']);
  });

  test('skončená akce se nezobrazí, probíhající ano', () {
    final result = split([
      item(
        'skoncila',
        startAt: DateTime(2026, 11, 10, 9),
        endAt: DateTime(2026, 11, 10, 10),
      ),
      item(
        'probiha',
        startAt: DateTime(2026, 11, 10, 11),
        endAt: DateTime(2026, 11, 10, 13),
      ),
    ]);
    // Probíhající akce už nejde odpovídat – je jen v „Dnes a zítra“.
    expect(result.unanswered, isEmpty);
    expect(result.soon, ['probiha']);
  });

  test('individuální trénink z rána jde splnit až do konce dne', () {
    final result = split([
      item(
        'rano',
        kind: TrainingKind.individual,
        startAt: DateTime(2026, 11, 10, 7),
        assignedTo: ['hrac'],
      ),
      item(
        'vcera',
        kind: TrainingKind.individual,
        startAt: DateTime(2026, 11, 9, 18),
        assignedTo: ['hrac'],
      ),
    ]);
    expect(result.soon, ['rano']);
  });

  test('trenér na akce neodpovídá – vidí je jen v „Dnes a zítra“', () {
    final result = split([
      item('zitra', startAt: DateTime(2026, 11, 11, 17), isCoach: true),
      item('za-tyden', startAt: DateTime(2026, 11, 17, 17), isCoach: true),
    ]);
    expect(result.unanswered, isEmpty);
    expect(result.soon, ['zitra']);
  });
}
