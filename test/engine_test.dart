import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/domain/use_cases/metrics.dart';
import 'package:stenofit/ui/features/training/view_model/engine.dart'
    show addExercise, finish;
import 'package:stenofit/data/journal/storage.dart';

void main() {
  test('weights, records, estimate and XP', () async {
    final db = Journal(NativeDatabase.memory());
    final b = Logbook(db, {});
    for (final kg in [10, 9, 12]) {
      addExercise(b, 'curl');
      final s = rows(rows(b.active!, 'items').first, 'sets').first;
      s.addAll({'kg': kg.toDouble(), 'count': 6, 'done': true});
      expect(volume(completed(b.active!)), kg * 6);
      expect(finish(b), kg == 9 ? 0 : 1);
    }
    expect(xp(b.history), 20);
    expect(achievements(b.history), ['First workout']);
    expect(estimate(100, 6), 120);
    expect(estimate(100, 11), isNull);
    expect(kilos(weight(55, 'lb'), 'lb'), closeTo(55, 1e-8));
    await b.pending;
    expect(
      (await db.read()).keys.where((k) => k.startsWith('work-')).length,
      3,
    );
    await db.close();
  });
}
