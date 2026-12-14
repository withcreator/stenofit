import 'package:stenofit/ui/core/widgets.dart';
import 'package:stenofit/ui/features/training/view/plans.dart';
import 'package:stenofit/ui/features/training/view/workout.dart';

import '../../progress/view/progress.dart';
import '../../training/view_model/engine.dart';
import '../view_model/today.dart';

class Agenda extends ConsumerWidget {
  const Agenda({super.key, required this.day, required this.today});
  final DateTime day, today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendar = ref.watch(workoutCalendarProvider);
    final completed = calendar.finished(day);
    final plans = calendar.scheduled(day);
    final unit = ref.watch(
      journalViewModelProvider.select((s) => s.profile.unit),
    );
    final past = day.isBefore(today);
    final current = day == today;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Heading(
          current
              ? 'Today’s workouts'
              : MaterialLocalizations.of(context).formatMediumDate(day),
        ),
        if (completed.isEmpty && plans.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Caption(
              past
                  ? 'No workouts logged on this day.'
                  : 'No workouts planned yet.',
            ),
          ),
        for (final work in completed) HistoryRow(work, unit),
        for (final plan in plans) _ScheduledWorkout(plan, day, today),
        if (!past)
          OutlinedButton.icon(
            onPressed: () => open(
              context,
              Workout(
                draft: ref.read(plansProvider.notifier).newPlan(),
                scheduledFor: day,
              ),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Plan workout'),
          ),
      ],
    );
  }
}

class _ScheduledWorkout extends ConsumerWidget {
  const _ScheduledWorkout(this.plan, this.day, this.today);
  final Session plan;
  final DateTime day, today;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(journalViewModelProvider.select((s) => s.active));
    final started = active?.id == plan.id;
    final past = day.isBefore(today);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Kicker(
            started
                ? 'In progress'
                : past
                ? 'Not logged'
                : 'Planned',
          ),
          Row(
            children: [
              Expanded(child: Text(plan.title, style: Brand.section)),
              if (!started) ...[
                if (!past)
                  IconButton(
                    tooltip: 'Edit plan',
                    onPressed: () =>
                        open(context, Workout(draft: plan, scheduledFor: day)),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                IconButton(
                  tooltip: 'Remove plan',
                  onPressed: () async {
                    if (await confirm(
                          context,
                          'Remove this workout from the calendar?',
                          action: 'Remove',
                        ) &&
                        context.mounted) {
                      ref.read(plansProvider.notifier).unschedule(plan);
                    }
                  },
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ],
          ),
          for (final item in plan.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(child: Text(item.exercise.name)),
                  Caption(counted(item.sets.length, 'set')),
                ],
              ),
            ),
          if (!day.isAfter(today) && active == null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: FilledButton.icon(
                onPressed: () => start(context, ref, plan),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start planned workout'),
              ),
            ),
        ],
      ),
    );
  }
}
