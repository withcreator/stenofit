import 'package:stenofit/ui/core/widgets.dart';
import 'package:stenofit/ui/features/premium/view/paywall.dart';
import 'package:stenofit/ui/features/settings/view/settings.dart';

import '../../progress/view/progress.dart';
import '../../settings/view_model/account.dart';
import '../view_model/today.dart';

class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref
        .watch(journalViewModelProvider.select((s) => s.profile.name))
        .trim();
    final pro = ref.watch(journalViewModelProvider.select((s) => s.premium));
    final signedIn = ref.watch(accountProvider).value == Connection.signedIn;
    final photo = signedIn
        ? ref.read(accountProvider.notifier).avatarUrl
        : null;
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(14) > 17;
    final awards = ref.watch(insightsProvider).awards.length;
    final first = name.split(RegExp(r'\s+')).first;
    return Row(
      children: [
        Expanded(
          child: Tooltip(
            message: 'Settings',
            child: InkWell(
              onTap: () => open(context, const Settings()),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: accent.withValues(alpha: .18),
                    foregroundImage: photo == null ? null : NetworkImage(photo),
                    onForegroundImageError: photo == null ? null : (_, _) {},
                    child: first.isEmpty
                        ? const Steno(38)
                        : Text(
                            first.characters.first.toUpperCase(),
                            style: Brand.section.copyWith(
                              color: context.colors.primary,
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      first.isEmpty ? 'Hey there' : 'Hey, $first',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Brand.section,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Tooltip(
          message: 'Achievements',
          child: TextButton.icon(
            onPressed: () => open(context, const Achievements()),
            style: TextButton.styleFrom(
              foregroundColor: context.colors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            icon: const Icon(Icons.emoji_events_outlined, size: 21),
            label: Text('$awards', style: Brand.label),
          ),
        ),
        if (compact && !pro)
          IconButton(
            tooltip: 'Go Pro',
            onPressed: () => offer(context, 'settings'),
            icon: const Icon(Icons.bolt_rounded, color: accent),
          )
        else if (pro)
          IconButton(
            tooltip: 'StenoFit Pro active',
            onPressed: () => offer(context, 'settings'),
            icon: const Icon(
              Icons.workspace_premium_rounded,
              color: accent,
              size: 28,
            ),
          )
        else
          TextButton.icon(
            style: TextButton.styleFrom(
              backgroundColor: context.colors.primary,
              foregroundColor: context.colors.onPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: const StadiumBorder(),
            ),
            onPressed: () => offer(context, 'settings'),
            icon: const Icon(Icons.bolt_rounded, color: accent, size: 19),
            label: const Text('Go Pro'),
          ),
      ],
    );
  }
}
