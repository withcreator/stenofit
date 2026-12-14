import 'package:stenofit/ui/core/widgets.dart';
import 'package:stenofit/domain/use_cases/metrics.dart';
import 'package:stenofit/ui/features/training/view/plans.dart';

import '../view_model/engine.dart';

class Completion extends ConsumerWidget {
  final Summary summary;
  const Completion(this.summary, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final work = summary.session;
    final unit = ref.watch(
      journalViewModelProvider.select((s) => s.profile.unit),
    );
    final load = weight(volume(completed(work.toRecord())), unit);
    return Scaffold(
      appBar: AppBar(title: const Text('Workout saved')),
      body: StackList([
        TweenAnimationBuilder<double>(
          tween: Tween(begin: .9, end: 1),
          duration: context.motion,
          builder: (_, scale, child) =>
              Transform.scale(scale: scale, child: child),
          child: const Steno(220),
        ),
        const SizedBox(height: 20),
        Kicker(work.title),
        Heading(
          summary.records == 0
              ? 'Workout complete'
              : counted(summary.records, 'personal best'),
          large: true,
        ),
        Caption(
          '${counted(work.done, 'completed set')}  ·  ${number(load)} $unit external volume',
        ),
        for (final movement in work.items)
          if (movement.sets.any((s) => s.done))
            ListTile(
              title: Text(movement.exercise.name),
              trailing: Text(
                counted(movement.sets.where((s) => s.done).length, 'set'),
              ),
            ),
        OutlinedButton(
          onPressed: () => editPlan(context, ref, source: work),
          child: const Text('Save as routine'),
        ),
      ]),
      bottomNavigationBar: Dock(
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ),
    );
  }
}
