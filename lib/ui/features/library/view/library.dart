import 'package:stenofit/ui/features/anatomy/view/rig.dart' show muscles;
import 'package:stenofit/ui/core/widgets.dart';
import 'package:stenofit/domain/models/catalog.dart';
import 'package:stenofit/ui/features/anatomy/view/surface.dart';
import 'package:stenofit/ui/features/anatomy/view/viewer.dart';
import 'package:stenofit/ui/features/premium/view/paywall.dart';
import 'package:stenofit/ui/features/training/view/workout.dart';

import '../../training/view_model/engine.dart';
import '../../today/view_model/today.dart';
import '../view_model/discovery.dart';
import 'equipment.dart';
import 'locked_exercise.dart';

class Library extends ConsumerStatefulWidget {
  final String? muscle;
  final bool choose;
  const Library({super.key, this.muscle, this.choose = false});
  @override
  ConsumerState<Library> createState() => _LibraryState();
}

class _LibraryState extends ConsumerState<Library> {
  final _route = Object();
  late bool _showModel = !widget.choose;
  Future<void> _expand(Filters filters) async {
    final id = await open<String>(
      context,
      Explorer(choose: true, initial: filters.muscle),
    );
    if (!mounted || id == null) return;
    ref
        .read(discoveryProvider(widget.muscle, route: _route).notifier)
        .selectMuscle(id);
  }

  @override
  Widget build(BuildContext context) {
    final provider = discoveryProvider(widget.muscle, route: _route);
    final filters = ref.watch(provider);
    final results = ref.watch(resultsProvider(widget.muscle, route: _route));
    final kit = ref.watch(journalViewModelProvider.select((s) => s.kit));
    final actions = ref.read(provider.notifier);
    final filtered =
        filters.muscle != null ||
        filters.movement != null ||
        filters.difficulty != null ||
        filters.all;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text(
          widget.choose ? 'Choose exercise' : 'Exercises',
          style: widget.choose ? Brand.section : Brand.title,
        ),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _showModel = !_showModel),
            icon: Icon(
              _showModel
                  ? Icons.visibility_off_outlined
                  : Icons.accessibility_new_rounded,
              size: 18,
            ),
            label: Text(
              _showModel ? 'Hide model' : 'Show model',
              style: Brand.small,
            ),
          ),
        ],
      ),
      body: StackList([
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded),
            hintText: 'Search exercises',
          ),
          onChanged: ref.read(provider.notifier).search,
        ),
        Row(
          children: [
            Expanded(
              child: FilterMenu(
                'Muscle',
                filters.muscle,
                muscles,
                actions.selectMuscle,
              ),
            ),
            TextButton.icon(
              icon: Icon(
                Icons.tune_rounded,
                size: 18,
                color: filtered ? context.colors.secondary : null,
              ),
              onPressed: () async {
                final selected = await showModalBottomSheet<Filters>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => FilterSheet(filters),
                );
                if (mounted && selected != null) {
                  ref.read(provider.notifier).update(selected);
                }
              },
              label: const Text('Filters'),
            ),
          ],
        ),
        AnimatedSize(
          duration: context.motion,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: !_showModel
              ? const SizedBox(width: double.infinity)
              : DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Viewer(
                      compact: true,
                      inlineFilter: true,
                      height: (MediaQuery.sizeOf(context).height * .29).clamp(
                        196,
                        300,
                      ),
                      selected: filters.muscle,
                      expand: () => _expand(filters),
                      select: (id) {
                        ref.read(journalViewModelProvider.notifier).muscle();
                        actions.selectMuscle(id == filters.muscle ? null : id);
                      },
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Kicker(
                counted(
                  results.visible.length + results.locked.length,
                  'exercise',
                ),
              ),
            ),
            Flexible(
              child: InkWell(
                onTap: () => open(context, const EquipmentPage()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    filters.all ? 'All equipment' : kit.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Brand.small.copyWith(
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (results.visible.isEmpty && results.locked.isEmpty) ...[
          const Heading('No matching exercises'),
          const Caption('Try a different search or include all equipment.'),
          TextButton(
            onPressed: () => ref
                .read(provider.notifier)
                .update(Filters(all: true, query: filters.query)),
            child: const Text('Clear filters and show all equipment'),
          ),
        ],
        for (final e in results.visible)
          _ExerciseRow(
            e,
            onTap: () {
              if (widget.choose) {
                Navigator.pop(context, e.id);
                return;
              }
              ref.read(journalViewModelProvider.notifier).exercise();
              open(context, Detail(e));
            },
          ),
        if (results.locked.isNotEmpty) ...[
          const SizedBox(height: 12),
          Kicker("${counted(results.locked.length, 'exercise')} with Pro"),
          for (final (index, exercise) in results.locked.indexed)
            LockedExercise(
              remaining: index == 0 ? results.locked.length : null,
              preview: _ExerciseRow(exercise),
            ),
        ],
      ]),
    );
  }
}

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow(this.exercise, {this.onTap});
  final Exercise exercise;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    leading: TargetImage(exercise.primary, 56),
    trailing: onTap == null
        ? null
        : Icon(
            exercise.animation == null
                ? Icons.chevron_right_rounded
                : Icons.play_circle_outline_rounded,
            size: 20,
            color: context.muted,
          ),
    title: Text(exercise.name),
    subtitle: Caption('${muscles[exercise.primary]}  ·  ${exercise.kit}'),
    onTap: onTap,
  );
}

class FilterSheet extends StatefulWidget {
  final Filters filters;
  const FilterSheet(this.filters, {super.key});
  @override
  State<FilterSheet> createState() => _FilterState();
}

class _FilterState extends State<FilterSheet> {
  late Filters current = widget.filters;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      children: [
        const Heading('Filter exercises'),
        FilterMenu(
          'Muscle',
          current.muscle,
          muscles,
          (v) => setState(() => current = current.copyWith(muscle: v)),
        ),
        FilterMenu('Difficulty', current.difficulty, const {
          'Beginner': 'Beginner',
          'Intermediate': 'Intermediate',
        }, (v) => setState(() => current = current.copyWith(difficulty: v))),
        FilterMenu('Movement', current.movement, {
          for (final e in catalog.values) e.category: e.category,
        }, (v) => setState(() => current = current.copyWith(movement: v))),
        SwitchListTile(
          title: const Text('All equipment'),
          value: current.all,
          onChanged: (v) => setState(() => current = current.copyWith(all: v)),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () => Navigator.pop(context, current),
          child: const Text('Apply filters'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(context, Filters(query: current.query)),
          child: const Text('Reset'),
        ),
      ],
    ),
  );
}

class FilterMenu extends StatelessWidget {
  final String label;
  final String? value;
  final Map<String, String> options;
  final ValueChanged<String?> select;
  const FilterMenu(
    this.label,
    this.value,
    this.options,
    this.select, {
    super.key,
  });
  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    onSelected: (v) => select(v.isEmpty ? null : v),
    itemBuilder: (_) => [
      PopupMenuItem(value: '', child: Text('Any $label')),
      for (final o in options.entries)
        PopupMenuItem(value: o.key, child: Text(o.value)),
    ],
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Flexible(
            child: Text(
              options[value] ?? label,
              style: Brand.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.expand_more_rounded, size: 20),
        ],
      ),
    ),
  );
}

class TargetImage extends StatelessWidget {
  final String id;
  final double height;
  const TargetImage(this.id, this.height, {super.key});
  static final _surfaces = <String, AnatomySurface>{};
  @override
  Widget build(BuildContext context) {
    final rear = const {
      'lat',
      'ham',
      'trap',
      'lower',
      'upper',
      'glute',
      'tri',
      'calf',
    }.contains(id);
    final leg = const {'quad', 'ham', 'inner', 'glute', 'calf'}.contains(id);
    final small = height < 100;
    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ColoredBox(
          color: small
              ? context.colors.surfaceContainerHighest
              : Colors.transparent,
          child: SizedBox(
            width: height,
            height: height,
            child: Transform.translate(
              offset: Offset(0, small ? (leg ? -21 : 16) : 0),
              child: CustomPaint(
                painter: AnatomyPainter(
                  _surfaces.putIfAbsent(
                    id,
                    () => AnatomySurface(rear ? 3.14159 : 0, {id}),
                  ),
                  small ? 1.95 : 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Explorer extends ConsumerStatefulWidget {
  final bool choose;
  final String? initial;
  const Explorer({super.key, this.choose = false, this.initial});
  @override
  ConsumerState<Explorer> createState() => _ExplorerState();
}

class _ExplorerState extends ConsumerState<Explorer> {
  late String? id = widget.initial;
  @override
  void initState() {
    super.initState();
    ref.read(journalViewModelProvider.notifier).explore();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Muscle explorer')),
    body: StackList([
      Viewer(
        height: MediaQuery.sizeOf(context).height * .54,
        selected: id,
        recent: ref.watch(insightsProvider).recent,
        select: (value) {
          ref.read(journalViewModelProvider.notifier).muscle();
          setState(() => id = value);
        },
      ),
      const Center(
        child: Caption('Pinch to zoom  ·  Flame shows the past 7 days'),
      ),
    ]),
    bottomNavigationBar: Dock(
      FilledButton(
        onPressed: id == null
            ? null
            : () {
                if (widget.choose) {
                  Navigator.pop(context, id);
                } else {
                  open(context, Library(muscle: id));
                }
              },
        child: const Text('Find exercises'),
      ),
    ),
  );
}

class Detail extends ConsumerWidget {
  final Exercise e;
  final bool inWorkout;
  const Detail(this.e, {super.key, this.inWorkout = false});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final premium = ref.watch(
      journalViewModelProvider.select((s) => s.premium),
    );
    if (!e.availableTo(premium)) return const Paywall('library');
    final guide = ref.watch(guideProvider(e));
    final alternatives = guide.alternatives;
    return Scaffold(
      appBar: AppBar(title: Text(e.category)),
      body: StackList([
        if (e.animation != null)
          Demo(e.id)
        else
          Center(child: TargetImage(e.primary, 210)),
        const SizedBox(height: 12),
        Kicker('${muscles[e.primary]}  /  ${e.level}'),
        Heading(e.name, large: true),
        Caption(e.kit),
        if (e.targets.length > 1)
          Caption(
            'Also works ${e.targets.skip(1).map((id) => muscles[id]).join(', ')}',
          ),
        const Heading('Technique'),
        for (final (index, step) in [e.setup, e.action].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '0${index + 1}   ',
                  style: Brand.label.copyWith(color: context.colors.secondary),
                ),
                Expanded(child: Text(step)),
              ],
            ),
          ),
        Surface(Text('Avoid • ${e.mistake}', style: Brand.label)),
        const SizedBox(height: 12),
        const Caption(
          'Preview guide pending professional review. Use a comfortable range and stop if you feel pain.',
        ),
        const Heading('Personal history'),
        Text(
          guide.personalBest == null
              ? 'No logged sets yet.'
              : 'Best  ·  ${guide.personalBest}',
        ),
        for (final line in guide.history) Caption(line),
        const Heading('Alternatives'),
        if (alternatives.isEmpty)
          const Caption('No other available matches with this gear.'),
        for (final alt in alternatives)
          ListTile(
            title: Text(alt.name),
            leading: TargetImage(alt.primary, 48),
            onTap: () => open(context, Detail(alt, inWorkout: inWorkout)),
          ),
      ]),
      bottomNavigationBar: inWorkout
          ? null
          : Dock(
              FilledButton(
                onPressed: () {
                  ref.read(plansProvider.notifier).append(e.id);
                  open(context, const Workout());
                },
                child: const Text('Add to workout'),
              ),
            ),
    );
  }
}
