import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
export 'package:stenofit/domain/models/records.dart' show Json;
import 'package:stenofit/domain/models/records.dart';
part 'storage.g.dart';

@Riverpod(keepAlive: true)
Future<Journal> journal(Ref ref) async {
  final dir = await getApplicationSupportDirectory();
  final db = Journal(
    NativeDatabase.createInBackground(File('${dir.path}/training.sqlite')),
  );
  ref.onDispose(db.close);
  db.initial = await db.read();
  return db;
}

class Journal extends GeneratedDatabase {
  Journal(super.executor);
  late final Map<String, Json> initial;
  @override
  int get schemaVersion => 1;
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      await customStatement(
        'CREATE TABLE journal (id TEXT PRIMARY KEY, payload TEXT NOT NULL)',
      );
    },
  );
  Future<Map<String, Json>> read() async => {
    for (final row in await customSelect('SELECT * FROM journal').get())
      row.read<String>('id'): jsonDecode(row.read<String>('payload')) as Json,
  };
  Future<void> put(Map<String, Json> entries) {
    final encoded = entries.map(
      (key, value) => MapEntry(key, jsonEncode(value)),
    );
    return transaction(() async {
      for (final e in encoded.entries) {
        await customStatement('INSERT OR REPLACE INTO journal VALUES (?,?)', [
          e.key,
          e.value,
        ]);
      }
    });
  }

  Future<void> clear() => customStatement('DELETE FROM journal');
}
