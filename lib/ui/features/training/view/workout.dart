import 'dart:async';

import 'package:flutter/services.dart';
import 'package:stenofit/ui/core/widgets.dart';
import 'package:stenofit/domain/use_cases/metrics.dart';
import 'package:stenofit/domain/models/records.dart' show now;
import 'package:stenofit/ui/features/library/view/library.dart';
import 'package:stenofit/ui/features/premium/view/paywall.dart';
import 'package:stenofit/ui/features/anatomy/view/viewer.dart';

import '../view_model/engine.dart';
import 'completion.dart';

class Workout extends ConsumerStatefulWidget {
  final Session? draft;
  final DateTime? scheduledFor;
  const Workout({super.key, this.draft, this.scheduledFor})
    : assert(scheduledFor == null || draft != null);
  @override
  ConsumerState<Workout> createState() => _WorkoutState();
}

class _WorkoutState extends ConsumerState<Workout> {
  int index = 0;
  bool saving = false;
  bool get editing => widget.draft != null;
  Training get actions => ref.read(trainingProvider(widget.draft).notifier);
  Future<void> _add() async {
    final id = await open<String>(context, const Library(choose: true));
    if (!mounted || id == null) return;
    actions.add(id);
    setState(
      () => index = ref.read(trainingProvider(widget.draft)).items.length - 1,
    );
  }

  Future<void> _finish(Session work) async {
    if (editing) {
      if (work.title.trim().isEmpty || work.items.isEmpty) {
        notice(context, 'Add a name and at least one exercise');
        return;
      }
      final day = widget.scheduledFor;
      if (day == null) {
        actions.save();
      } else {
        actions.schedule(day);
      }
      Navigator.pop(context);
      return;
    }
    if (work.done == 0) {
      notice(context, 'Complete a set first');
      return;
    }
    if (!await confirm(
          context,
          'Save ${counted(work.done, 'completed set')} and finish?',
        ) ||
        !mounted) {
      return;
    }
    setState(() => saving = true);
    final summary = await actions.complete();
    if (!mounted) return;
    final navigator = Navigator.of(context);
    navigator.pop();
    if (summary != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            summary.records > 0
                ? 'Saved  ·  ${counted(summary.records, 'personal best')}'
                : 'Workout saved',
          ),
          action: SnackBarAction(
            label: 'View',
            onPressed: () {
              if (navigator.mounted) {
                navigator.push(
                  MaterialPageRoute(builder: (_) => Completion(summary)),
                );
              }
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final work = ref.watch(trainingProvider(widget.draft));
    final guided =
        ref.watch(
          journalViewModelProvider.select(
            (s) => s.profile.mode == 'Guided' && s.canGuide,
          ),
        ) &&
        !editing;
    final current = index.clamp(
      0,
      work.items.isEmpty ? 0 : work.items.length - 1,
    );
    final unit = ref.watch(
      journalViewModelProvider.select((s) => s.profile.unit),
    );
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          widget.scheduledFor != null
              ? MaterialLocalizations.of(context)
                    .formatMediumDate(widget.scheduledFor!)
              : editing
              ? 'Routine'
              : work.title,
        ),
        actions: [
          if (!editing)
            TextButton(
              onPressed: () {
                if (!guided && !ref.read(journalViewModelProvider).canGuide) {
                  offer(context, 'guided');
                  return;
                }
                ref
                    .read(journalViewModelProvider.notifier)
                    .choose('mode', guided ? 'Classic' : 'Guided');
              },
              child: Text(
                guided ? 'Use Classic' : 'Use Guided',
                style: Brand.small,
              ),
            ),
        ],
      ),
      body: AbsorbPointer(
        absorbing: saving,
        child: StackList([
          if (editing)
            TextFormField(
              initialValue: work.title,
              onChanged: actions.rename,
              decoration: InputDecoration(
                labelText: widget.scheduledFor == null
                    ? 'Routine name'
                    : 'Workout name',
              ),
            ),
          if (!editing) ...[
            Row(
              children: [
                Expanded(child: Kicker(guided ? 'Guided' : 'Classic')),
                Caption('${work.done} of ${work.total} sets'),
              ],
            ),
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween(end: work.total == 0 ? 0 : work.done / work.total),
              duration: context.motion,
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 5,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            if (work.rest > 0) RestClock(work.rest, actions.skipRest),
          ],
          if (work.items.isEmpty) ...[
            const SizedBox(height: 40),
            const Heading('Start with an exercise', large: true),
            Caption(
              editing
                  ? 'Choose exercises and set your targets.'
                  : 'Choose a movement and record each set as you go.',
            ),
            const SizedBox(height: 24),
          ],
          for (final (i, item) in work.items.indexed)
            if (!guided || i == current)
              ExerciseBlock(
                key: ValueKey(item.id),
                actions: actions,
                item: item,
                index: i,
                length: work.items.length,
                guided: guided,
                editing: editing,
                unit: unit,
              ),
          if (guided && work.items.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Previous',
                  onPressed: current > 0
                      ? () => setState(() => index = current - 1)
                      : null,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Caption('Exercise ${current + 1} of ${work.items.length}'),
                IconButton(
                  tooltip: 'Next',
                  onPressed: current + 1 < work.items.length
                      ? () => setState(() => index = current + 1)
                      : null,
                  icon: const Icon(Icons.arrow_forward_rounded),
                ),
              ],
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
          if (!editing)
            TextButton(
              onPressed: () async {
                if (await confirm(
                      context,
                      'Discard this workout?',
                      action: 'Discard',
                    ) &&
                    context.mounted) {
                  actions.discard();
                  Navigator.pop(context);
                }
              },
              child: const Caption('Discard workout'),
            ),
        ]),
      ),
      bottomNavigationBar: Dock(
        FilledButton(
          onPressed: saving ? null : () => _finish(work),
          child: Text(
            widget.scheduledFor != null
                ? 'Save plan'
                : editing
                ? 'Save routine'
                : 'Finish workout',
          ),
        ),
      ),
    );
  }
}

class ExerciseBlock extends StatelessWidget {
  final Training actions;
  final Movement item;
  final int index, length;
  final bool guided, editing;
  final String unit;
  const ExerciseBlock({
    super.key,
    required this.actions,
    required this.item,
    required this.index,
    required this.length,
    required this.guided,
    required this.editing,
    required this.unit,
  });
  Future<void> _menu(BuildContext context, String command) async {
    switch (command) {
      case 'Guide':
        await open(context, Detail(item.exercise, inWorkout: true));
      case 'Move up':
        actions.reorder(index, index - 1);
      case 'Move down':
        actions.reorder(index, index + 1);
      case 'Replace':
        final id = await open<String>(
          context,
          Library(choose: true, muscle: item.exercise.primary),
        );
        if (id == null || !context.mounted) return;
        if (await confirm(context, 'Replace exercise and clear its sets?') &&
            context.mounted) {
          actions.replace(index, id);
        }
      case 'Remove':
        if (await confirm(context, 'Remove this exercise and its sets?') &&
            context.mounted) {
          actions.remove(index);
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final exercise = item.exercise;
    final previous = actions.previous(exercise.id);
    final current = item.sets.indexWhere((s) => !s.done);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: Text(exercise.name, style: Brand.section)),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz),
              onSelected: (value) => _menu(context, value),
              itemBuilder: (_) => [
                for (final option in [
                  if (!editing) 'Guide',
                  if (index > 0) 'Move up',
                  if (index < length - 1) 'Move down',
                  'Replace',
                  'Remove',
                ])
                  PopupMenuItem(value: option, child: Text(option)),
              ],
            ),
          ],
        ),
        if (guided) ...[
          if (exercise.animation != null)
            Demo(exercise.id)
          else
            Center(child: TargetImage(exercise.primary, 160)),
          Text('${exercise.setup} ${exercise.action}'),
          Caption('Avoid • ${exercise.mistake}'),
          const SizedBox(height: 16),
          Kicker(
            current < 0
                ? 'All sets complete'
                : 'Set ${current + 1} of ${item.sets.length}',
          ),
        ],
        if (previous != null) Caption('Previous  ·  $previous'),
        const SizedBox(height: 4),
        for (final (i, lift) in item.sets.indexed)
          SetFields(
            key: ValueKey(lift.id),
            lift: lift,
            unit: unit,
            row: i,
            editing: editing,
            type: exercise.type,
            change: (next) => actions.change(index, i, next),
            remove: item.sets.length < 2
                ? null
                : () => actions.removeSet(index, i),
            toggle: () {
              if (!actions.toggle(index, i)) {
                notice(context, 'Enter positive values for this set');
              }
            },
          ),
        TextButton.icon(
          onPressed: () => actions.addSet(index),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('Add set'),
        ),
        const Divider(),
      ],
    );
  }
}

class SetFields extends StatelessWidget {
  final Lift lift;
  final String type, unit;
  final bool editing;
  final int row;
  final ValueChanged<Lift> change;
  final VoidCallback toggle;
  final VoidCallback? remove;
  const SetFields({
    super.key,
    required this.lift,
    required this.type,
    required this.unit,
    required this.editing,
    required this.row,
    required this.change,
    required this.toggle,
    required this.remove,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Row(
      children: [
        SizedBox(width: 24, child: Text('${row + 1}', style: Brand.label)),
        if (type == 'load' || type == 'assist')
          Expanded(
            child: TextFormField(
              key: ValueKey(unit),
              readOnly: lift.done,
              canRequestFocus: !lift.done,
              style: Brand.numeric,
              textAlign: TextAlign.center,
              initialValue: lift.kg == 0 ? '' : number(weight(lift.kg, unit)),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                LengthLimitingTextInputFormatter(8),
              ],
              decoration: InputDecoration(
                labelText: type == 'assist' ? 'Assist $unit' : unit,
              ),
              onChanged: (v) => change(
                lift.copyWith(
                  kg: kilos(double.tryParse(v.replaceAll(',', '.')) ?? 0, unit),
                ),
              ),
            ),
          ),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            readOnly: lift.done,
            canRequestFocus: !lift.done,
            style: Brand.numeric,
            textAlign: TextAlign.center,
            initialValue: lift.count == 0 ? '' : '${lift.count}',
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
            decoration: InputDecoration(
              labelText: type == 'time' ? 'Seconds' : 'Reps',
            ),
            onChanged: (v) =>
                change(lift.copyWith(count: int.tryParse(v) ?? 0)),
          ),
        ),
        if (!editing)
          IconButton(
            tooltip: 'Complete set',
            onPressed: toggle,
            icon: AnimatedSwitcher(
              duration: context.motion,
              child: Icon(
                lift.done ? Icons.check_circle : Icons.circle_outlined,
                key: ValueKey(lift.done),
                color: lift.done ? accent : context.muted,
                size: 28,
              ),
            ),
          ),
        if (remove != null)
          IconButton(
            tooltip: 'Remove set',
            onPressed: () async {
              if (!lift.done ||
                  await confirm(context, 'Remove completed set?')) {
                if (context.mounted) remove?.call();
              }
            },
            icon: const Icon(Icons.remove_rounded),
          ),
      ],
    ),
  );
}

class RestClock extends StatefulWidget {
  final int deadline;
  final VoidCallback skip;
  const RestClock(this.deadline, this.skip, {super.key});
  @override
  State<RestClock> createState() => _RestState();
}

class _RestState extends State<RestClock> {
  Timer? timer;
  int get remaining => ((widget.deadline - now()) / 1000).ceil();
  void schedule() {
    timer?.cancel();
    if (remaining > 0) {
      timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (remaining <= 0) timer.cancel();
        setState(() {});
      });
    }
  }

  @override
  void initState() {
    super.initState();
    schedule();
  }

  @override
  void didUpdateWidget(RestClock old) {
    super.didUpdateWidget(old);
    if (widget.deadline != old.deadline) schedule();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => remaining <= 0
      ? const SizedBox.shrink()
      : TextButton.icon(
          onPressed: widget.skip,
          icon: const Icon(Icons.timer_outlined),
          label: Text('Rest  ·  $remaining s     Skip'),
        );
}
