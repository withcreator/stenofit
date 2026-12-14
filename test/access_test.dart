import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stenofit/data/platform/cloud.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/ui/core/scope.dart';
import 'package:stenofit/data/journal/storage.dart';
import 'package:stenofit/ui/features/premium/view/paywall.dart';
import 'package:stenofit/ui/features/training/view/plans.dart';

void main() {
  test('cross-device merge is idempotent and tombstones win', () {
    final a = <String, Json>{
      'work-1': {'modified': 1},
      'template-a': {'modified': 2},
    };
    final b = <String, Json>{
      'work-1': {'modified': 3},
      'template-a': {'modified': 4, 'deleted': true},
      'work-2': {'modified': 2},
      'local': {'expiry': 999},
    };
    final merged = merge(a, b);
    expect(merged.length, 3);
    expect(merged['work-1']!['modified'], 3);
    expect(merged['template-a']!['deleted'], true);
    expect(merge(merged, a), merged);
    expect(merge(merged, b), merged);
  });
  test('cache expires', () async {
    final b = Logbook(Journal(NativeDatabase.memory()), {});
    b.local['expiry'] = now() - 1;
    expect(b.premium, isFalse);
    b.local['expiry'] = now() + 5000;
    expect(b.premium, isTrue);
    await b.db.close();
  });
  testWidgets('fourth template gated, simulate purchase, lapse, restore', (
    t,
  ) async {
    final db = Journal(NativeDatabase.memory());
    await t.runAsync(db.read);
    final b = Logbook(db, {
      for (int i = 0; i < 3; i++) 'template-$i': session('Template $i'),
    });
    await t.pumpWidget(
      Scope(
        book: b,
        child: const MaterialApp(home: Scaffold(body: Train())),
      ),
    );
    Future<void> tap(String s) async {
      await t.ensureVisible(find.text(s));
      await t.tap(find.text(s));
      await t.pumpAndSettle();
    }

    await tap('Create routine');
    expect(find.byType(Paywall), findsOneWidget);
    await tap('Simulate Pro');
    expect(b.canCreate, isTrue);
    await tap('Simulate lapse');
    expect(b.canCreate, isFalse);
    await tap('Restore purchases');
    expect(b.premium, isTrue);
    await b.pending;
    await db.close();
  });
}
