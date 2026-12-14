import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:stenofit/domain/models/records.dart';

import 'cloud.dart' as cloud;
import 'services.dart';
part 'account.g.dart';

@Riverpod(keepAlive: true)
AccountRepository accountRepository(Ref ref) => DeviceAccount();

abstract interface class AccountRepository {
  bool get connected;
  bool get authenticated;
  String? get avatarUrl;
  Future<void> initialize(bool analytics);
  Future<String> login(String? owner, bool apple);
  Future<Map<String, Json>> sync(String? owner, Map<String, Json> records);
  Future<void> signOut();
  Future<void> remove();
  Future<void> analytics(bool value);
  Future<void> schedule(int id, bool enabled, int hour, int minute);
  Future<void> reset({required bool clearReminders});
}

class DeviceAccount implements AccountRepository {
  @override
  bool get connected => cloud.connected;
  @override
  bool get authenticated => cloud.account != null;
  @override
  String? get avatarUrl => cloud.account?.photoURL;
  @override
  Future<void> initialize(bool analytics) => cloud.initializeCloud(analytics);
  @override
  Future<String> login(String? owner, bool apple) => cloud.login(owner, apple);
  @override
  Future<Map<String, Json>> sync(String? owner, Map<String, Json> records) =>
      cloud.sync(owner, records);
  @override
  Future<void> signOut() => FirebaseAuth.instance.signOut();
  @override
  Future<void> remove() => cloud.deleteCloud();
  @override
  Future<void> analytics(bool value) => cloud.consent(value);
  @override
  Future<void> schedule(int id, bool enabled, int hour, int minute) =>
      reminder(id, enabled, hour: hour, minute: minute);
  @override
  Future<void> reset({required bool clearReminders}) async {
    if (cloud.syncing) throw StateError('Sync busy');
    if (connected) {
      await analytics(false);
      await signOut();
    }
    if (!clearReminders) return;
    await setupAlerts();
    await alerts.cancelAll();
  }
}
