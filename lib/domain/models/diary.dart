import 'package:freezed_annotation/freezed_annotation.dart';

import 'records.dart';
import 'catalog.dart';
part 'diary.freezed.dart';

@freezed
abstract class Profile with _$Profile {
  const factory Profile({
    required String name,
    required String profile,
    required String theme,
    required String mode,
    required String unit,
    required String goal,
    required int weekly,
    required int minutes,
    required bool intro,
    required List<String> focus,
  }) = _Profile;
  factory Profile.fromRecord(Json fields) {
    final data = {...defaults(), ...fields};
    return Profile(
      name: data['name'],
      profile: data['profile'],
      theme: data['theme'],
      mode: data['mode'],
      unit: data['unit'],
      goal: data['goal'],
      weekly: data['weekly'],
      minutes: data['minutes'],
      intro: data['intro'],
      focus: List<String>.from(data['focus']),
    );
  }
}

@freezed
abstract class Kit with _$Kit {
  const factory Kit({
    required String id,
    required String title,
    required Set<String> gear,
  }) = _Kit;
  factory Kit.fromRecord(Json data) => Kit(
    id: data['id'],
    title: data['title'],
    gear: Set<String>.from(data['gear']),
  );
}

@freezed
abstract class Lift with _$Lift {
  const Lift._();
  const factory Lift({
    required String id,
    @Default(0) double kg,
    @Default(0) int count,
    @Default(false) bool done,
  }) = _Lift;
  factory Lift.fromRecord(Json row) => Lift(
    id: row['id'],
    kg: (row['kg'] as num).toDouble(),
    count: row['count'],
    done: row['done'],
  );
  Json toRecord() => {'id': id, 'count': count, 'done': done, 'kg': kg};
}

@freezed
abstract class Movement with _$Movement {
  const Movement._();
  const factory Movement({
    required String id,
    required Exercise exercise,
    required List<Lift> sets,
  }) = _Movement;
  factory Movement.fromRecord(Json data) => Movement(
    id: data['id'],
    exercise: catalog[data['exercise']]!,
    sets: rows(data, 'sets').map(Lift.fromRecord).toList(),
  );
  Json toRecord() => {
    'id': id,
    'exercise': exercise.id,
    'sets': sets.map((s) => s.toRecord()).toList(),
  };
}

@freezed
abstract class Session with _$Session {
  const Session._();
  const factory Session({
    required String id,
    required String title,
    required int start,
    int? end,
    @Default(0) int rest,
    String? restSet,
    required List<Movement> items,
  }) = _Session;
  factory Session.fromRecord(Json data) => Session(
    id: data['id'],
    title: data['title'],
    start: data['start'],
    end: data['end'],
    rest: data['rest'] ?? 0,
    restSet: data['restSet'],
    items: rows(data, 'items').map(Movement.fromRecord).toList(),
  );
  Json toRecord() => {
    'id': id,
    'title': title,
    'start': start,
    'end': ?end,
    'rest': rest,
    'restSet': ?restSet,
    'items': items.map((m) => m.toRecord()).toList(),
  };
  int get total => items.fold(0, (n, m) => n + m.sets.length);
  int get done => items.expand((m) => m.sets).where((s) => s.done).length;
  bool availableTo(bool premium) =>
      items.every((m) => m.exercise.availableTo(premium));
  bool fits(Kit kit) => items.every((m) => m.exercise.fits(kit.gear));
}

@freezed
abstract class Diary with _$Diary {
  const Diary._();
  const factory Diary({
    required Profile profile,
    required List<Kit> kits,
    required List<Session> history,
    required List<Session> templates,
    @Default({}) Map<String, List<Session>> schedule,
    required Session? active,
    required bool premium,
    required bool failed,
    required Set<String> enabled,
  }) = _Diary;
  Kit get kit =>
      kits.firstWhere((k) => k.id == profile.profile, orElse: () => kits.first);
  bool get canCreate => premium || templates.length < 3;
  bool get canGuide => premium || history.length < 3;
}
