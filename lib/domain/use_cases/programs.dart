import '../models/records.dart';
import '../models/diary.dart';

const programs = {
  'First full body': 'squat knees bridge bird',
  'Upper body': 'push prone curl',
  'Lower body': 'lunge bridge calf',
  'Push': 'floor press rope',
  'Pull': 'pulley row hammer',
  'Legs': 'back leg ham calf',
  'Dumbbells only': 'goblet floor row curl',
};
Json routine(String name) => session(name)
  ..['items'] = [
    for (final id in programs[name]!.split(' '))
      block(id)..['sets'] = [for (var i = 0; i < 2; i++) setEntry()],
  ];
Json repeat(Json source) {
  final copy = session(source['title']);
  copy['items'] = rows(clone(source), 'items');
  for (final i in rows(copy, 'items')) {
    for (final s in rows(i, 'sets')) {
      s['done'] = false;
    }
  }
  return copy;
}

final routines = programs.keys
    .map((name) => Session.fromRecord(routine(name)))
    .toList(growable: false);
const proPrograms = {'Push', 'Pull', 'Legs'};
