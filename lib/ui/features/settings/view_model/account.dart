import 'package:stenofit/domain/models/records.dart';

import 'dart:convert';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/data/platform/account.dart';
part 'account.g.dart';

enum Connection { offline, signedOut, signedIn }

@Riverpod(keepAlive: true)
class Account extends _$Account {
  late final AccountRepository _account;
  late final JournalRepository _journal;
  @override
  Future<Connection> build() {
    _account = ref.watch(accountRepositoryProvider);
    _journal = ref.watch(journalRepositoryProvider);
    return _initialize();
  }

  Future<Connection> _initialize() async {
    await _account.initialize(_journal.local['analytics'] == true);
    return _status;
  }

  String? get avatarUrl => _account.avatarUrl;

  Connection get _status {
    if (!_account.connected) return Connection.offline;
    return _account.authenticated ? Connection.signedIn : Connection.signedOut;
  }

  void _refresh() => state = AsyncData(_status);
  Future<void> login(bool apple) async {
    final owner = await _account.login(_journal.local['owner'], apple);
    _journal.change('local', {..._journal.local, 'owner': owner});
    await _journal.pending;
    _refresh();
  }

  Future<void> signOut() async {
    await _account.signOut();
    _refresh();
  }

  Future<void> sync() async {
    await _journal.pending;
    if (_journal.failed) throw StateError('Unsaved local data');
    final owner = _journal.local['owner'] as String?;
    final updates = await _account.sync(owner, _journal.syncSnapshot());
    if (owner != _journal.local['owner']) throw StateError('Account changed');
    _journal.commit({
      for (final e in updates.entries)
        if (newer(_journal.data[e.key], e.value)) e.key: e.value,
    }, remote: true);
    await _journal.pending;
    if (_journal.failed) throw StateError('Local save failed');
  }

  Future<void> remove() async {
    await _account.remove();
    _journal.change('local', {..._journal.local}..remove('owner'));
    _refresh();
  }

  Future<void> analytics(bool value) async {
    await _account.analytics(value);
    _journal.change('local', {..._journal.local, 'analytics': value});
  }

  Future<void> schedule(String key, bool enabled, int hour, int minute) async {
    final id = ['', 'rest', 'planned', 'weekly'].indexOf(key);
    await _account.schedule(id, enabled, hour, minute);
    _journal.change('local', {..._journal.local, key: enabled});
  }

  Future<void> erase() async {
    await _account.reset(
      clearReminders: const [
        'rest',
        'planned',
        'weekly',
      ].any((key) => _journal.local[key] == true),
    );
    await _journal.wipe();
    _refresh();
  }

  String export() => jsonEncode({..._journal.data}..remove('local'));
}
