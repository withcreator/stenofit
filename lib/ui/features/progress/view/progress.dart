import 'package:stenofit/ui/core/widgets.dart';
import 'package:stenofit/domain/use_cases/insights.dart';
import 'package:stenofit/domain/models/catalog.dart';
import 'package:stenofit/domain/use_cases/metrics.dart';
import 'package:stenofit/ui/features/anatomy/view/rig.dart' show muscles;
import 'package:stenofit/ui/features/library/view/library.dart';
import 'package:stenofit/ui/features/training/view/plans.dart';
import 'package:stenofit/ui/features/premium/view/paywall.dart';

import '../../training/view/completion.dart';
import '../../training/view_model/engine.dart' show Summary;
import '../../today/view_model/today.dart';

class Best extends StatelessWidget {
  final BestLift lift;
  const Best(this.lift, {super.key});
  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(lift.exercise.name),
    subtitle: Caption(lift.change ?? 'First session'),
    leading: const Icon(Icons.emoji_events_outlined, color: accent),
    trailing: Text(lift.best, style: Brand.label),
    onTap: () => open(context, Detail(lift.exercise)),
  );
}

class Progress extends ConsumerStatefulWidget {
  const Progress({super.key});
  @override
  ConsumerState<Progress> createState() => _ProgressState();
}

class _ProgressState extends ConsumerState<Progress> {
  bool month = false;
  String? id;
  String metric = 'Workouts';
  @override
  Widget build(BuildContext context) {
    final insights = ref.watch(insightsProvider);
    final premium = ref.watch(
      journalViewModelProvider.select((s) => s.premium),
    );
    final history = ref.watch(
      journalViewModelProvider.select((s) => s.history),
    );
    final selected = insights.exercises.contains(id) ? id : null;
    final unit = insights.unit;
    final estimate = selected == null ? 0 : insights.estimateFor(selected);
    return StackList([
      const Heading('Progress', large: true),
      if (history.isEmpty) ...[
        const SizedBox(height: 32),
        const Steno(184),
        const Heading('Your first rep starts here'),
        const Caption(
          'Finish a workout to see your progress, best lifts and training history.',
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => start(context, ref),
          child: const Text('Start workout'),
        ),
      ] else ...[
        FilterMenu('All exercises', selected, {
          for (final key in insights.exercises) key: catalog[key]!.name,
        }, (value) => setState(() => id = value)),
        const SizedBox(height: 16),
        Row(
          children: [
            for (final option in [false, true])
              Expanded(
                child: SelectionTab(
                  option ? 'Monthly' : 'Weekly',
                  selected: month == option,
                  onTap: () => setState(() => month = option),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TrendChart(
          trend: insights.trend(metric, month, selected),
          metric: metric,
          unit: unit,
          month: month,
        ),
        Wrap(
          spacing: 12,
          children: [
            for (final label in ['Workouts', 'Sets', 'Volume', 'Top weight'])
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: metric == label
                      ? context.colors.secondary
                      : context.muted,
                ),
                onPressed: () => setState(() => metric = label),
                child: Text(label, style: Brand.small),
              ),
          ],
        ),
        if (metric == 'Volume')
          const Caption(
            'External load × reps. Excludes assistance and bodyweight.',
          ),
        const Heading('Personal records'),
        for (final key in insights.exercises)
          if (selected == null || key == selected) Best(insights.best(key)),
        if (premium &&
            selected != null &&
            catalog[selected]?.type == 'load' &&
            estimate > 0)
          Caption(
            'Estimated 1RM  ·  ${number(weight(estimate, unit))} $unit\nEpley estimate for 1–10 reps.',
          ),
        const Heading('Muscle distribution'),
        if (!premium)
          OutlinedButton(
            onPressed: () => offer(context, 'insights'),
            child: const Text('Explore Pro insights'),
          )
        else
          for (final entry in insights.distribution.entries)
            ListTile(
              title: Text(muscles[entry.key]!),
              trailing: Text(counted(entry.value, 'primary set')),
            ),
      ],
      ListTile(
        title: const Text('Achievements', style: Brand.section),
        subtitle: Caption('${insights.points} XP earned'),
        trailing: const Icon(Icons.arrow_forward_rounded),
        onTap: () => open(context, const Achievements()),
      ),
      if (history.isNotEmpty) const Heading('Workout history'),
      for (final session in history)
        if (selected == null ||
            session.items.any((m) => m.exercise.id == selected))
          HistoryRow(session, unit),
    ]);
  }
}

class SelectionTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const SelectionTab(
    this.label, {
    super.key,
    required this.selected,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: context.motion,
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 2,
              color: selected ? accent : context.colors.outlineVariant,
            ),
          ),
        ),
        child: Text(
          label,
          style: Brand.label.copyWith(
            color: selected ? context.colors.primary : context.muted,
          ),
        ),
      ),
    ),
  );
}

class TrendChart extends StatelessWidget {
  final Trend trend;
  final String metric, unit;
  final bool month;
  const TrendChart({
    super.key,
    required this.trend,
    required this.metric,
    required this.unit,
    required this.month,
  });
  @override
  Widget build(BuildContext context) {
    final suffix = ['Volume', 'Top weight'].contains(metric) ? ' $unit' : '';
    final delta = trend.difference;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Kicker(metric),
        Text('${number(trend.values.last)}$suffix', style: Brand.display),
        Caption(
          '${delta > 0 ? '+' : ''}${number(delta)}$suffix vs last ${month ? 'month' : 'week'}',
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (index, value) in trend.values.indexed)
              Expanded(
                child: Semantics(
                  label: '${trend.labels[index]}, ${number(value)}$suffix',
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        height: 148,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (value > 0)
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Caption(number(value)),
                                ),
                              const SizedBox(height: 4),
                              AnimatedContainer(
                                duration: context.motion,
                                curve: Curves.easeOut,
                                width: 28,
                                height: value == 0
                                    ? 2
                                    : 120 * value / trend.peak,
                                decoration: BoxDecoration(
                                  color: value == 0
                                      ? context.colors.surfaceContainerHighest
                                      : index == 5
                                      ? accent
                                      : context.colors.outlineVariant,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(child: Caption(trend.labels[index])),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class HistoryRow extends ConsumerWidget {
  final Session session;
  final String unit;
  const HistoryRow(this.session, this.unit, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: Text(session.title),
    subtitle: Caption(
      '${date(session.end!)}  ·  ${counted(session.done, 'set')}',
    ),
    children: [
      for (final item in session.items)
        ListTile(
          title: Text(item.exercise.name),
          subtitle: Caption(
            item.sets
                .map(
                  (s) => describe({
                    ...s.toRecord(),
                    'exercise': item.exercise.id,
                  }, unit),
                )
                .join('  ·  '),
          ),
        ),
      Wrap(
        children: [
          TextButton(
            onPressed: () {
              final records = ref.read(insightsProvider).recordsFor(session);
              open(context, Completion(Summary(session, records)));
            },
            child: const Text('Recap'),
          ),
          TextButton(
            onPressed: () => start(context, ref, session),
            child: Text(
              ref.watch(
                    journalViewModelProvider.select((s) => s.active != null),
                  )
                  ? 'Resume active'
                  : 'Repeat',
            ),
          ),
          TextButton(
            onPressed: () => editPlan(context, ref, source: session),
            child: const Text('Save as routine'),
          ),
        ],
      ),
    ],
  );
}

class Achievements extends ConsumerWidget {
  const Achievements({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(insightsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: StackList([
        const Steno(184),
        Text('Level ${1 + info.points ~/ 100}', style: Brand.display),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: info.points % 100 / 100,
          minHeight: 6,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 8),
        Caption(
          '${info.points} XP  ·  ${100 - info.points % 100} to the next level',
        ),
        const Heading('Milestones'),
        for (final title in [
          'First workout',
          'Five training days',
          'Twenty training days',
        ])
          ListTile(
            leading: Icon(
              info.awards.contains(title)
                  ? Icons.verified_rounded
                  : Icons.circle_outlined,
              color: info.awards.contains(title) ? accent : context.muted,
            ),
            title: Text(title),
            trailing: Text(
              info.awards.contains(title) ? 'Earned' : 'Upcoming',
              style: Brand.small,
            ),
          ),
        const Caption(
          'Earn 20 XP on each day you train. Rest days never take points away.',
        ),
      ]),
    );
  }
}
