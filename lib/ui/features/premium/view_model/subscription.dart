import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stenofit/data/journal/logbook.dart';
import 'package:stenofit/data/platform/store.dart';
import 'package:stenofit/data/platform/services.dart';
import 'package:stenofit/domain/models/records.dart';
export 'package:stenofit/data/platform/store.dart' show StorePlan;
part 'subscription.g.dart';

@Riverpod(keepAlive: true)
Future<bool> billing(Ref ref) async {
  final repo = ref.watch(storeRepositoryProvider);
  final journal = ref.watch(journalRepositoryProvider);
  Timer? timer;
  ref.onDispose(() {
    timer?.cancel();
    unawaited(repo.close());
  });
  await repo.connect((expiry) {
    timer?.cancel();
    journal.change('local', {...journal.local, 'expiry': expiry});
    final delay = expiry - now();
    if (delay > 0 && delay < 2147483647) {
      timer = Timer(
        Duration(milliseconds: delay + 1),
        () => journal.change('local', journal.local),
      );
    }
  });
  return repo.available;
}

@riverpod
class Subscription extends _$Subscription {
  late StoreRepository _store;
  late JournalRepository _journal;
  bool get simulated => preview;
  @override
  Future<List<StorePlan>> build(String placement) async {
    _store = ref.watch(storeRepositoryProvider);
    _journal = ref.watch(journalRepositoryProvider);
    event(Event.paywall_viewed);
    if (!await ref.watch(billingProvider.future)) return [];
    return _store.load(placement);
  }

  void simulate(bool enabled) {
    if (!preview) return;
    _journal.change('local', {
      ..._journal.local,
      if (enabled) 'mockReceipt': true,
      'preview': enabled,
    });
  }

  Future<String> restore() async {
    if (preview) {
      simulate(_journal.local['mockReceipt'] == true);
    } else {
      await _store.restore();
    }
    if (!_journal.premium) return 'No active subscription found.';
    event(Event.purchase_restored);
    return 'Pro restored';
  }

  Future<String> purchase(StorePlan plan) => _store.purchase(plan);
}
