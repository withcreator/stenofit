import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stenofit/domain/models/records.dart';
import 'package:stenofit/domain/models/diary.dart';
import 'package:stenofit/domain/models/catalog.dart';

import 'storage.dart';
part 'logbook.g.dart';

@Riverpod(keepAlive: true)
JournalRepository journalRepository(Ref ref) =>
    throw StateError('Bind the opened journal at startup');

abstract interface class JournalRepository implements Listenable {
  Diary snapshot();
  Map<String, Json> syncSnapshot();
  Json get prefs;
  Json get local;
  Json? get active;
  List<Json> get history;
  Map<String, Json> get data;
  Future<void> get pending;
  bool get failed;
  bool get premium;
  void preference(String key, Object value);
  void change(String key, Json value);
  void commit(Map<String, Json> changes, {bool remote = false});
  Future<void> wipe();
}

class Logbook extends ChangeNotifier implements JournalRepository {
  @override
  Map<String, Json> syncSnapshot() => {
    for (final entry in data.entries)
      if (const ['work-', 'template-', 'gear-'].any(entry.key.startsWith))
        entry.key: clone(entry.value),
  };
  @override
  Diary snapshot() => Diary(
    profile: Profile.fromRecord(prefs),
    kits: profiles.map(Kit.fromRecord).toList(),
    history: _sessions ??= history
        .map(Session.fromRecord)
        .toList(growable: false),
    templates: templates.map(Session.fromRecord).toList(),
    schedule: _schedule(),
    active: active == null ? null : Session.fromRecord(active!),
    premium: premium,
    failed: failed,
    enabled: local.keys.where((key) => local[key] == true).toSet(),
  );
  Map<String, List<Session>> _schedule() {
    final byDay = <String, List<Session>>{};
    for (final entry in group('schedule')) {
      final day = entry['day'] as String;
      (byDay[day] ??= []).add(Session.fromRecord(entry));
    }
    return byDay.map(
      (key, value) => MapEntry(key, List<Session>.unmodifiable(value)),
    );
  }

  Logbook(this.db, this.data) {
    _initialize();
  }
  void _initialize() {
    data.putIfAbsent('prefs', defaults);
    data.putIfAbsent('local', () => {});
  }

  List<Session>? _sessions;
  final Journal db;
  @override
  final Map<String, Json> data;
  @override
  Json get prefs => data['prefs']!;
  @override
  Json get local => data['local']!;
  @override
  Json? get active => data['active']?['id'] == null ? null : data['active'];
  @override
  bool get premium =>
      kDebugMode &&
          const String.fromEnvironment('ADAPTY_KEY').isEmpty &&
          local['preview'] == true ||
      (local['expiry'] ?? 0) > now();
  bool get canCreate => premium || templates.length < 3;
  List<Json> group(String prefix) => [
    for (final e in data.entries)
      if (e.key.startsWith('$prefix-') && e.value['deleted'] != true) e.value,
  ];
  List<Json> get templates => group('template');
  @override
  List<Json> get history =>
      group('work')..sort((a, b) => (b['end'] as int).compareTo(a['end']));
  @override
  Future<void> pending = Future.value();
  @override
  bool failed = false;
  final dirty = <String>{};
  @override
  void change(String key, Json value) => commit({key: value});
  @override
  void preference(String key, Object value) =>
      change('prefs', prefs..[key] = value);
  @override
  void commit(Map<String, Json> changes, {bool remote = false}) {
    for (final e in changes.entries) {
      if (!remote) e.value['modified'] = now();
      data[e.key] = e.value;
    }
    if (changes.keys.any((key) => key.startsWith('work-'))) _sessions = null;
    dirty.addAll(changes.keys);
    final keys = dirty.toSet();
    final snapshot = {for (final k in keys) k: clone(data[k]!)};
    pending = pending.then((_) async {
      try {
        await db.put(snapshot);
        dirty.removeAll(keys);
        if (failed) {
          failed = false;
          notifyListeners();
        }
      } catch (_) {
        dirty.addAll(keys);
        failed = true;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  @override
  Future<void> wipe() async {
    await pending;
    await db.clear();
    _sessions = null;
    data.clear();
    _initialize();
    dirty.clear();
    failed = false;
    notifyListeners();
  }
}

extension Profiles on Logbook {
  List<Json> get profiles => [...group('gear'), ...presets];
  Json get profile => profiles.firstWhere(
    (p) => p['id'] == prefs['profile'],
    orElse: () => presets.first,
  );
  Set<String> get gear => (profile['gear'] as List).cast<String>().toSet();
}
