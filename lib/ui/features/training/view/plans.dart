import 'package:stenofit/ui/core/widgets.dart';
import 'package:stenofit/domain/use_cases/programs.dart';
import 'package:stenofit/ui/features/premium/view/paywall.dart';
import 'package:stenofit/ui/features/library/view/library.dart';

import 'workout.dart';
import '../view_model/engine.dart';

void editPlan(
  BuildContext context,
  WidgetRef ref, {
  Session? source,
  bool duplicate = true,
}) {
  if (duplicate && !ref.read(journalViewModelProvider).canCreate) {
    offer(context, 'templates');
    return;
  }
  final draft = duplicate
      ? ref.read(plansProvider.notifier).duplicate(source)
      : source;
  open(context, Workout(draft: draft));
}

Future<void> start(BuildContext context, WidgetRef ref, [Session? plan]) async {
  final diary = ref.read(journalViewModelProvider);
  if (diary.active == null &&
      plan != null &&
      !plan.availableTo(diary.premium)) {
    offer(context, 'library');
    return;
  }
  final ready = await ref.read(plansProvider.notifier).start(plan, (
    exercise,
    alternative,
  ) {
    if (!context.mounted) return Future.value();
    return showDialog<bool>(
      context: context,
      builder: (dialog) => SimpleDialog(
        title: Text('${exercise.name} needs ${exercise.kit}'),
        children: [
          if (alternative != null)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text('Use ${alternative.name} instead'),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Keep original this time'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  });
  if (ready && context.mounted) await open(context, const Workout());
}

class Train extends ConsumerWidget {
  const Train({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(journalViewModelProvider.select((s) => s.active));
    final plans = ref.watch(plansProvider);
    return StackList([
      const Heading('Train', large: true),
      if (active != null) ...[
        Text(active.title, style: Brand.section),
        Caption('${active.done} of ${active.total} sets complete'),
        const SizedBox(height: 16),
      ],
      FilledButton.icon(
        onPressed: () => start(context, ref),
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(active != null ? 'Resume workout' : 'Start empty workout'),
      ),
      const Heading('My routines'),
      for (final plan in plans) PlanTile(plan, custom: true),
      OutlinedButton.icon(
        onPressed: () => editPlan(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Create routine'),
      ),
      const Heading('Programs'),
      const Caption(
        'Two sets per movement. Choose a comfortable effort. These routines await fitness review.',
      ),
      const SizedBox(height: 8),
      for (final plan in routines)
        PlanTile(plan, locked: proPrograms.contains(plan.title)),
    ]);
  }
}

class PlanTile extends ConsumerWidget {
  final Session plan;
  final bool custom, locked;
  const PlanTile(
    this.plan, {
    super.key,
    this.custom = false,
    this.locked = false,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diary = ref.watch(journalViewModelProvider);
    final gated = locked && !diary.premium;
    return ListTile(
      leading: plan.items.isEmpty
          ? null
          : TargetImage(plan.items.first.exercise.primary, 56),
      title: Text(plan.title),
      subtitle: Caption(
        '${plan.items.length} exercises  ·  ${plan.total} sets${plan.fits(diary.kit) ? '' : '  ·  Check gear'}',
      ),
      onTap: () async {
        if (gated) {
          offer(context, 'programs');
          return;
        }
        if (diary.active != null) {
          notice(context, 'Finish or discard your current workout first.');
          return;
        }
        final launch = await showModalBottomSheet<bool>(
          context: context,
          showDragHandle: true,
          builder: (sheet) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              children: [
                Heading(plan.title),
                for (final item in plan.items)
                  ListTile(
                    title: Text(item.exercise.name),
                    subtitle: Caption(item.exercise.kit),
                    trailing: Text(
                      '× ${item.sets.length}',
                      style: Brand.numeric,
                    ),
                  ),
                FilledButton(
                  onPressed: () => Navigator.pop(sheet, true),
                  child: const Text('Start workout'),
                ),
              ],
            ),
          ),
        );
        if (launch == true && context.mounted) await start(context, ref, plan);
      },
      trailing: gated
          ? const Icon(Icons.lock_outline_rounded)
          : PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz),
              onSelected: (action) async {
                if (action == 'Delete') {
                  if (await confirm(
                        context,
                        'Delete routine?',
                        action: 'Delete',
                      ) &&
                      context.mounted) {
                    ref.read(plansProvider.notifier).delete(plan.id);
                  }
                  return;
                }
                editPlan(
                  context,
                  ref,
                  source: plan,
                  duplicate: action == 'Duplicate',
                );
              },
              itemBuilder: (_) => [
                for (final action in [
                  'Duplicate',
                  if (custom) ...['Edit', 'Delete'],
                ])
                  PopupMenuItem(value: action, child: Text(action)),
              ],
            ),
    );
  }
}
