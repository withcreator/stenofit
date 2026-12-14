import 'dart:async';

import 'package:stenofit/ui/core/widgets.dart';
import 'package:stenofit/ui/features/anatomy/view/rig.dart' show muscles;
import 'package:stenofit/ui/features/anatomy/view/viewer.dart';
import 'package:stenofit/ui/features/library/view/library.dart';
import 'package:stenofit/ui/features/library/view/equipment.dart';
import 'package:stenofit/ui/features/training/view/plans.dart';

import '../../progress/view/progress.dart';
import '../view_model/today.dart';
import 'agenda.dart';
import 'calendar.dart';
import 'profile_header.dart';

class Today extends ConsumerStatefulWidget {
  const Today({super.key});
  @override
  ConsumerState<Today> createState() => _TodayState();
}

class _TodayState extends ConsumerState<Today> {
  String? muscle;
  DateTime? selection;
  Timer? _midnight;
  @override
  void initState() {
    super.initState();
    _watchDate();
  }

  void _watchDate() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(tomorrow.difference(now), () {
      setState(() {});
      _watchDate();
    });
  }

  @override
  void dispose() {
    _midnight?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final day = selection ?? today;
    final current = day == today;
    final profile = ref.watch(
      journalViewModelProvider.select((s) => s.profile),
    );
    final active = ref.watch(
      journalViewModelProvider.select((s) => s.active != null),
    );
    final kit = ref.watch(journalViewModelProvider.select((s) => s.kit));
    final insights = ref.watch(insightsProvider);
    final plans = ref.watch(workoutCalendarProvider).scheduled(day);
    return StackList([
      const ProfileHeader(),
      WeekStrip(
        day: day,
        today: today,
        select: (value) =>
            setState(() => selection = value == today ? null : value),
      ),
      if (!current || plans.isNotEmpty)
        Agenda(key: ValueKey(day), day: day, today: today),
      const SizedBox(height: 16),
      DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surfaceContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Viewer(
                compact: true,
                height: (MediaQuery.sizeOf(context).height * .36).clamp(
                  230,
                  390,
                ),
                recent: insights.recent,
                selected: muscle,
                expand: () => open(context, Explorer(initial: muscle)),
                select: (id) {
                  ref.read(journalViewModelProvider.notifier).muscle();
                  setState(() => muscle = id);
                },
              ),
              if (muscle != null)
                TextButton(
                  onPressed: () => open(context, Library(muscle: muscle)),
                  child: Text('Explore ${muscles[muscle]} exercises →'),
                ),
              const SizedBox(height: 10),
              if (current && (active || plans.isEmpty))
                FilledButton.icon(
                  onPressed: () => start(context, ref),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(active ? 'Resume workout' : 'Start workout'),
                ),
            ],
          ),
        ),
      ),
      ListTile(
        leading: const Icon(Icons.tune_rounded, size: 20),
        title: Text(kit.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => open(context, const EquipmentPage()),
      ),
      if (current) ...[
        if (plans.isEmpty) Agenda(key: ValueKey(day), day: day, today: today),
        const SizedBox(height: 24),
        WeekGoal(count: insights.weekly, goal: profile.weekly),
        if (insights.exercises.isNotEmpty) ...[
          const Heading('Recent strength'),
          for (final key in insights.exercises.take(2))
            Best(insights.best(key)),
        ],
        const Heading('For you'),
        PlanTile(ref.watch(suggestedPlanProvider)),
      ],
    ]);
  }
}

class WeekGoal extends StatelessWidget {
  final int count, goal;
  const WeekGoal({super.key, required this.count, required this.goal});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox.square(
        dimension: 52,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: (count / goal).clamp(0, 1)),
                duration: context.motion,
                builder: (context, value, child) => CircularProgressIndicator(
                  value: value,
                  strokeCap: StrokeCap.round,
                  strokeWidth: 5,
                  backgroundColor: context.colors.outlineVariant,
                  color: accent,
                ),
              ),
            ),
            Text('$count', style: Brand.section),
          ],
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$count of $goal workouts this week', style: Brand.label),
            Caption(
              count >= goal
                  ? 'Weekly goal reached'
                  : count == 0
                  ? 'Start with one session.'
                  : '${goal - count} more to reach your goal',
            ),
          ],
        ),
      ),
    ],
  );
}
