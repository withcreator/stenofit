import 'dart:io';

import 'package:url_launcher/url_launcher.dart';
import 'package:stenofit/ui/core/widgets.dart';

import '../view_model/subscription.dart';

const privacyUrl = String.fromEnvironment('PRIVACY_URL'),
    termsUrl = String.fromEnvironment('TERMS_URL');
void offer(BuildContext context, String placement) =>
    open(context, Paywall(placement));
Future<void> link(BuildContext context, String url) async {
  try {
    if (url.startsWith('https://') &&
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      return;
    }
  } catch (_) {
    debugPrint('Link unavailable');
  }
  if (context.mounted) notice(context, 'Link unavailable in this build.');
}

class Paywall extends ConsumerStatefulWidget {
  final String placement;
  const Paywall(this.placement, {super.key});
  @override
  ConsumerState<Paywall> createState() => _PaywallState();
}

class _PaywallState extends ConsumerState<Paywall> {
  bool busy = false;
  String feedback = '';
  Future<void> _run(Future<String> Function() task) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      feedback = await task();
    } catch (_) {
      feedback = 'Store request failed. Check your connection and try again.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = subscriptionProvider(widget.placement);
    final products = ref.watch(provider);
    final model = ref.read(provider.notifier);
    final premium = ref.watch(
      journalViewModelProvider.select((s) => s.premium),
    );
    final ready = ref.watch(billingProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(
        title: const Text('${Brand.name} Pro'),
        leading: CloseButton(onPressed: () => Navigator.maybePop(context)),
      ),
      body: StackList([
        const Steno(144),
        Heading(premium ? 'Pro is active' : 'More ways to train', large: true),
        for (final label in [
          'Unlimited guided sessions and routines',
          'Every exercise and program',
          'Muscle distribution and strength estimates',
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.check_rounded, color: accent, size: 20),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: Brand.small)),
              ],
            ),
          ),
        const SizedBox(height: 12),
        if (model.simulated) ...[
          const Kicker('Development preview'),
          const Caption('Simulation only. No charges or purchases.'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => model.simulate(true),
            child: const Text('Simulate Pro'),
          ),
          TextButton(
            onPressed: () => model.simulate(false),
            child: const Text('Simulate lapse'),
          ),
        ] else
          products.when(
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => OutlinedButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text('Retry loading plans'),
            ),
            data: (plans) => Column(
              children: [
                if (plans.isEmpty)
                  const Caption(
                    'Store unavailable. You can continue for free.',
                  ),
                for (final plan in plans)
                  ListTile(
                    title: Text(plan.title),
                    subtitle: Text('${plan.price} / ${plan.period}'),
                    trailing: const Icon(Icons.arrow_forward_rounded),
                    onTap:
                        busy ||
                            premium ||
                            privacyUrl.isEmpty ||
                            termsUrl.isEmpty
                        ? null
                        : () => _run(() => model.purchase(plan)),
                  ),
                const Caption(
                  'Renews automatically at the displayed rate for each billing period until cancelled in store settings. Cancel before the renewal date. Your logged history stays free.',
                ),
              ],
            ),
          ),
        if (model.simulated || ready)
          TextButton(
            onPressed: busy ? null : () => _run(model.restore),
            child: const Text('Restore purchases'),
          ),
        if (busy) const LinearProgressIndicator(),
        if (feedback.isNotEmpty) Text(feedback),
        TextButton(
          onPressed: () => link(
            context,
            Platform.isIOS
                ? 'https://apps.apple.com/account/subscriptions'
                : 'https://play.google.com/store/account/subscriptions',
          ),
          child: const Caption('Manage subscriptions'),
        ),
        if (privacyUrl.isNotEmpty)
          TextButton(
            onPressed: () => link(context, privacyUrl),
            child: const Text('Privacy policy'),
          ),
        if (termsUrl.isNotEmpty)
          TextButton(
            onPressed: () => link(context, termsUrl),
            child: const Text('Terms of use'),
          ),
        TextButton(
          onPressed: () => Navigator.maybePop(context),
          child: Text(premium ? 'Close' : 'Continue free'),
        ),
      ]),
    );
  }
}
