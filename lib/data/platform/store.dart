import 'dart:async';

import 'package:adapty_flutter/adapty_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:stenofit/domain/models/records.dart';

import 'services.dart';
part 'store.g.dart';

const storeKey = String.fromEnvironment('ADAPTY_KEY');
const preview = kDebugMode && storeKey == '';
@Riverpod(keepAlive: true)
Adapty storeClient(Ref ref) => Adapty();
@Riverpod(keepAlive: true)
StoreRepository storeRepository(Ref ref) =>
    AdaptyStore(ref.watch(storeClientProvider));

abstract interface class StoreRepository {
  Future<void> connect(void Function(int) onExpiry);
  Future<List<StorePlan>> load(String placement);
  Future<String> purchase(StorePlan plan);
  Future<void> restore();
  bool get available;
  Future<void> close();
}

class StorePlan {
  final String title, price, period;
  final AdaptyPaywallProduct _product;
  const StorePlan(this.title, this.price, this.period, this._product);
}

class AdaptyStore implements StoreRepository {
  final Adapty _client;
  StreamSubscription<AdaptyProfile>? _updates;
  void Function(int)? _write;
  bool _ready = false;
  AdaptyStore(this._client);
  @override
  bool get available => _ready;
  void _update(AdaptyProfile profile) {
    final level = profile.accessLevels['pro'];
    if (level == null || !level.isActive) {
      _write?.call(0);
      return;
    }
    _write?.call(
      level.expiresAt?.millisecondsSinceEpoch ??
          (level.isLifetime ? 8640000000000000 : now() + 3600000),
    );
  }

  @override
  Future<void> connect(void Function(int) onExpiry) async {
    if (storeKey.isEmpty) return;
    _write = onExpiry;
    try {
      await _client.activate(
        configuration: AdaptyConfiguration(apiKey: storeKey),
      );
      if (_write == null) return;
      _ready = true;
      _updates = _client.didUpdateProfileStream.listen(_update);
      _update(await _client.getProfile());
    } catch (e) {
      debugPrint('Store unavailable: ${e.runtimeType}');
    }
  }

  @override
  Future<List<StorePlan>> load(String placement) async {
    final flow = await _client.getFlow(placementId: placement);
    final products = await _client.getPaywallProducts(flow: flow);
    await _client.logShowFlow(flow: flow);
    return [
      for (final p in products)
        if (p.price.localizedString != null &&
            p.subscription?.localizedPeriod != null)
          StorePlan(
            p.localizedTitle,
            p.price.localizedString!,
            p.subscription!.localizedPeriod!,
            p,
          ),
    ];
  }

  @override
  Future<String> purchase(StorePlan plan) async {
    final result = await _client.makePurchase(product: plan._product);
    if (result is AdaptyPurchaseResultSuccess) {
      _update(result.profile);
      event(Event.subscription_purchased);
      if (result.profile.accessLevels['pro']?.activeIntroductoryOfferType ==
          'free_trial') {
        event(Event.trial_started);
      }
      return 'Purchase complete';
    }
    return result is AdaptyPurchaseResultPending
        ? 'Purchase pending.'
        : 'Purchase cancelled.';
  }

  @override
  Future<void> restore() async => _update(await _client.restorePurchases());
  @override
  Future<void> close() async {
    _write = null;
    await _updates?.cancel();
  }
}
