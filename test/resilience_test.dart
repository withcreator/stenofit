import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/data/journal/storage.dart';
import 'package:stenofit/ui/features/training/view_model/engine.dart'
    show addExercise, finish;
import 'package:stenofit/data/platform/validation.dart';
import 'package:stenofit/domain/use_cases/metrics.dart';
import 'package:stenofit/domain/use_cases/programs.dart';

void main() {
  test(
    'close and reopen physical SQLite file with an edited session',
    () async {
      final dir = await Directory.systemTemp.createTemp('stenofit-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/test.sqlite');
      final b = Logbook(Journal(NativeDatabase(file)), {});
      addExercise(b, 'plank');
      rows(
        rows(b.active!, 'items').first,
        'sets',
      ).first.addAll({'count': 30, 'done': true});
      b.change('active', b.active!);
      await b.pending;
      await b.db.close();
      final db = Journal(NativeDatabase(file));
      final reopened = Logbook(db, await db.read());
      expect(completed(reopened.active!).single['count'], 30);
      expect(finish(reopened), 1);
      await reopened.pending;
      await db.close();
    },
  );
  test('reject incompatible catalog reference in cloud restore', () {
    final data = routine('Upper body')..['modified'] = 12;
    Json decode() => decodeRecord('template-${data['id']}', {
      'modified': 12,
      'payload': jsonEncode(data),
    });
    expect(decode()['id'], data['id']);
    rows(data, 'items').first['exercise'] = 'unknown';
    expect(decode, throwsFormatException);
  });
  test('only external loads count, assistance PR favors less assistance', () {
    final a = {'exercise': 'assist', 'count': 3, 'kg': 10.0};
    final b = {...a, 'kg': 15.0};
    expect(record([b, a]), a);
    expect(volume([a, b]), 0);
    expect(number(100.0), '100');
    expect(number(0), '0');
  });
}
