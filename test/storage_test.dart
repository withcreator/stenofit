import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stenofit/data/journal/storage.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/domain/models/records.dart';

void main() {
  test('journal persists snapshots and wipes', () async {
    final db = Journal(NativeDatabase.memory());
    final b = Logbook(db, {});
    b.change('active', session('A'));
    b.preference('weekly', 4);
    await b.pending;
    expect((await db.read())['active']?['title'], 'A');
    await b.wipe();
    expect(await db.read(), isEmpty);
    await db.close();
  });
}
