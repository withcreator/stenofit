import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stenofit/ui/features/progress/view/progress.dart';
import 'package:stenofit/ui/core/design.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/ui/core/scope.dart';
import 'package:stenofit/data/journal/storage.dart';

Json _session(int day) {
  final item = block('curl');
  rows(item, 'sets').single.addAll({'kg': 15.0, 'count': 8, 'done': true});
  return session('Upper body $day')
    ..['end'] = DateTime(2026, 12, day).millisecondsSinceEpoch
    ..['items'] = [item];
}

void main() {
  testWidgets('reopening a tied performance keeps the original personal best', (
    tester,
  ) async {
    final db = Journal(NativeDatabase.memory());
    addTearDown(db.close);
    final records = [_session(1), _session(2)];
    final book = Logbook(db, {
      for (final work in records) "work-${work['id']}": work,
    });
    await tester.pumpWidget(
      Scope(
        book: book,
        child: MaterialApp(
          theme: Brand.theme(Brightness.light),
          home: Scaffold(
            body: ListView(
              children: [
                for (final session in book.snapshot().history)
                  HistoryRow(session, 'kg'),
              ],
            ),
          ),
        ),
      ),
    );
    for (final day in [2, 1]) {
      await tester.tap(find.text('Upper body $day'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Recap'));
      await tester.pumpAndSettle();
      expect(
        find.text(day == 1 ? '1 personal best' : 'Workout complete'),
        findsOneWidget,
      );
      expect(find.textContaining('1 completed set  ·  120 kg'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Upper body $day'));
      await tester.pumpAndSettle();
    }
  });
}
