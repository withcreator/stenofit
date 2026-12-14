import 'dart:convert';

import 'package:uuid/uuid.dart';

typedef Json = Map<String, dynamic>;
String uid() => const Uuid().v4();
int now() => DateTime.now().millisecondsSinceEpoch;
Json clone(Json source) => jsonDecode(jsonEncode(source)) as Json;
List<Json> rows(Json data, String key) => (data[key] as List).cast<Json>();
Json setEntry() => {'id': uid(), 'kg': 0.0, 'count': 0, 'done': false};
Json block(String exercise) => {
  'id': uid(),
  'exercise': exercise,
  'sets': [setEntry()],
};
Json session(String title) => {
  'id': uid(),
  'title': title,
  'items': <Json>[],
  'start': now(),
};
Json defaults() => {
  'intro': false,
  'weekly': 3,
  'minutes': 45,
  'focus': <String>[],
  'mode': 'Guided',
  'unit': 'kg',
  'profile': 'gym',
  'goal': 'Build strength',
  'name': '',
  'theme': 'System',
};
bool newer(Json? old, Json incoming) =>
    old == null ||
    (incoming['modified'] as int) > (old['modified'] as int) ||
    (incoming['modified'] == old['modified'] &&
        jsonEncode(incoming).compareTo(jsonEncode(old)) > 0);
