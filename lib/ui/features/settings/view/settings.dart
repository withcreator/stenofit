import 'dart:convert';
import 'dart:io';

import 'package:share_plus/share_plus.dart';
import 'package:stenofit/ui/core/widgets.dart';
import 'package:stenofit/ui/features/onboarding/view/welcome.dart';
import 'package:stenofit/ui/features/library/view/equipment.dart';
import 'package:stenofit/ui/features/premium/view/paywall.dart';

import '../view_model/account.dart';

class Settings extends ConsumerStatefulWidget {
  const Settings({super.key});
  @override
  ConsumerState<Settings> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<Settings> {
  bool busy = false;
  Future<void> run(Future<void> Function() task, String message) async {
    if (busy || !mounted) return;
    setState(() => busy = true);
    try {
      await task();
      if (mounted) notice(context, message);
    } catch (e) {
      debugPrint('Settings action failed: ${e.runtimeType}');
      if (mounted) {
        notice(
          context,
          'Could not complete the action. Check permissions, your network or account and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _export() async {
    final box = context.findRenderObject()! as RenderBox;
    final payload = ref.read(accountProvider.notifier).export();
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(utf8.encode(payload), mimeType: 'application/json'),
        ],
        fileNameOverrides: ['stenofit.json'],
        sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final diary = ref.watch(journalViewModelProvider);
    final status = ref.watch(accountProvider);
    final account = ref.read(accountProvider.notifier);
    final online = status.value == Connection.signedIn;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: AbsorbPointer(
        absorbing: busy,
        child: StackList([
          if (busy || status.isLoading) const LinearProgressIndicator(),
          const Kicker('Your profile'),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: diary.profile.name,
            decoration: const InputDecoration(labelText: 'First name'),
            onChanged: (v) => ref
                .read(journalViewModelProvider.notifier)
                .choose('name', v.trim()),
          ),
          ListTile(
            title: const Text('Equipment'),
            subtitle: Caption(diary.kit.title),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => open(context, const EquipmentPage()),
          ),
          ListTile(
            title: Text(diary.premium ? 'Manage Pro' : 'Explore Pro'),
            trailing: const Icon(Icons.arrow_forward_rounded),
            onTap: () => offer(context, 'settings'),
          ),
          const Divider(),
          const Heading('Training'),
          const Caption('Weight unit'),
          const Choices(['kg', 'lb'], 'unit'),
          const SizedBox(height: 12),
          const Caption('Workout mode'),
          const Choices(['Guided', 'Classic'], 'mode'),
          const SizedBox(height: 12),
          const Caption('Weekly goal'),
          const Choices([1, 2, 3, 4, 5, 6, 7], 'weekly'),
          const Heading('Appearance'),
          const Choices(['System', 'Light', 'Dark'], 'theme'),
          const Heading('Reminders'),
          for (final entry in {
            'rest': 'Rest timer',
            'planned': 'Planned workout • Mondays',
            'weekly': 'Weekly goal • Monday 9 am',
          }.entries)
            SwitchListTile(
              title: Text(entry.value),
              value: diary.enabled.contains(entry.key),
              onChanged: (enabled) async {
                var time = TimeOfDay(
                  hour: entry.key == 'weekly' ? 9 : 18,
                  minute: 0,
                );
                if (entry.key == 'planned' && enabled) {
                  final choice = await showTimePicker(
                    context: context,
                    initialTime: time,
                  );
                  if (choice == null || !context.mounted) return;
                  time = choice;
                }
                await run(
                  () => account.schedule(
                    entry.key,
                    enabled,
                    time.hour,
                    time.minute,
                  ),
                  'Reminder updated',
                );
              },
            ),
          const Heading('Account and privacy'),
          if (status.hasError)
            TextButton(
              onPressed: () => ref.invalidate(accountProvider),
              child: const Text('Retry account setup'),
            ),
          if (status.value == Connection.offline)
            const Caption(
              'Local only. Uninstalling may erase your journal. Cloud backup is unavailable in this build.',
            ),
          if (online || status.value == Connection.signedOut) ...[
            Caption(
              online
                  ? 'Signed in. Sync manually after training.'
                  : 'Sign in to back up your data.',
            ),
            const Caption(
              'Sync includes completed workouts, equipment and routines. Latest edits win. Current workouts stay on this device.',
            ),
            for (final apple in [false, if (Platform.isIOS) true])
              TextButton(
                onPressed: () =>
                    run(() => account.login(apple), 'Account connected'),
                child: Text(
                  '${online ? 'Link or verify' : 'Sign in'} with ${apple ? 'Apple' : 'Google'}',
                ),
              ),
            if (online) ...[
              FilledButton(
                onPressed: () => run(account.sync, 'Sync complete'),
                child: const Text('Sync now'),
              ),
              TextButton(
                onPressed: () =>
                    run(account.signOut, 'Signed out • local data retained'),
                child: const Text('Sign out'),
              ),
              TextButton(
                onPressed: () async {
                  if (await confirm(
                    context,
                    'Delete cloud records and login? Verify your sign-in first. Local data stays here. This does not cancel subscriptions.',
                    action: 'Delete',
                  )) {
                    await run(account.remove, 'Cloud account deleted');
                  }
                },
                child: const Text('Delete cloud account'),
              ),
            ],
            SwitchListTile(
              title: const Text('Analytics and crash reports'),
              subtitle: const Caption(
                'Share usage events and diagnostic reports with Firebase. No exercise or weight fields are sent in usage events.',
              ),
              value: diary.enabled.contains('analytics'),
              onChanged: (value) =>
                  run(() => account.analytics(value), 'Privacy updated'),
            ),
          ],
          ListTile(
            title: const Text('Export journal'),
            trailing: const Icon(Icons.ios_share_rounded),
            onTap: () => run(_export, 'Export closed'),
          ),
          ListTile(
            title: Text(
              'Erase local data',
              style: TextStyle(color: context.colors.error),
            ),
            onTap: () async {
              if (!await confirm(
                context,
                'Erase all local data including unsynced workouts? Cloud records will remain.',
                action: 'Erase',
              )) {
                return;
              }
              await run(() async {
                await account.erase();
                if (context.mounted) {
                  Navigator.popUntil(context, (route) => route.isFirst);
                }
              }, 'Local data erased');
            },
          ),
          if (privacyUrl.isNotEmpty)
            ListTile(
              title: const Text('Privacy policy'),
              onTap: () => link(context, privacyUrl),
            ),
          if (termsUrl.isNotEmpty)
            ListTile(
              title: const Text('Terms'),
              onTap: () => link(context, termsUrl),
            ),
          ListTile(
            title: const Text('Open source licenses'),
            onTap: () =>
                showLicensePage(context: context, applicationName: Brand.name),
          ),
          const Caption(
            'General fitness information only. Consult a qualified professional for individual guidance.',
          ),
        ]),
      ),
    );
  }
}
