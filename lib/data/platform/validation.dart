import 'dart:convert';

import 'package:stenofit/domain/models/catalog.dart';
import 'package:stenofit/domain/models/records.dart';

/// Reject corrupt or incompatible records before committing anything locally.
Json decodeRecord(String key, Json envelope) {
  final data = jsonDecode(envelope['payload']) as Json;
  void require(bool valid) {
    if (!valid) throw const FormatException('Unsupported training data');
  }

  require(data['modified'] is int && data['modified'] == envelope['modified']);
  if (key.startsWith('template-') && data['deleted'] == true) return data;
  require(
    data['id'] is String && key.split('-').skip(1).join('-') == data['id'],
  );
  require(data['title'] is String);
  if (key.startsWith('gear-')) {
    require((data['gear'] as List).every(equipment.containsKey));
    return data;
  }
  final finished = key.startsWith('work-');
  require(finished || key.startsWith('template-'));
  if (finished) {
    require(
      data['end'] is int && data['end'] >= 0 && data['end'] < 8640000000000000,
    );
  }
  final ids = <String>{};
  require(rows(data, 'items').isNotEmpty);
  for (final item in rows(data, 'items')) {
    require(item['id'] is String && ids.add(item['id']));
    require(catalog.containsKey(item['exercise']));
    require(rows(item, 'sets').isNotEmpty);
    for (final set in rows(item, 'sets')) {
      require(set['id'] is String && ids.add(set['id']));
      require(
        set['count'] is int && set['count'] >= 0 && set['done'] == finished,
      );
      require(set['kg'] is num && set['kg'].isFinite && set['kg'] >= 0);
      set['kg'] = (set['kg'] as num).toDouble();
    }
  }
  return data;
}
