import 'package:stenofit/ui/core/widgets.dart';

class Welcome extends ConsumerStatefulWidget {
  const Welcome({super.key});
  @override
  ConsumerState<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends ConsumerState<Welcome> {
  bool showSetup = false;

  @override
  void initState() {
    super.initState();
    ref.read(journalViewModelProvider.notifier).onboard();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(
      journalViewModelProvider.select((s) => s.profile),
    );
    final model = ref.read(journalViewModelProvider.notifier);
    final heroSize = (MediaQuery.sizeOf(context).height * .36).clamp(
      170.0,
      320.0,
    );
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        automaticallyImplyLeading: false,
        leading: showSetup
            ? BackButton(onPressed: () => setState(() => showSetup = false))
            : null,
        title: const Text(Brand.name, style: Brand.section),
        actions: [
          if (!showSetup)
            TextButton(onPressed: model.enter, child: const Text('Skip')),
        ],
      ),
      body: AnimatedSwitcher(
        duration: context.motion,
        child: StackList(key: ValueKey(showSetup), [
          if (!showSetup) ...[
            const SizedBox(height: 24),
            Steno(heroSize),
            const SizedBox(height: 32),
            const Text('Every rep\ncounts.', style: Brand.display),
            const SizedBox(height: 16),
            const Text(
              'Find the right exercises. Log your sets. See yourself get stronger.',
            ),
            const SizedBox(height: 20),
            const Caption('Start offline. No account needed.'),
          ] else ...[
            const Heading('How do you train?', large: true),
            const Caption('You can switch modes during any workout.'),
            const SizedBox(height: 24),
            SelectionRow(
              'I’m starting out',
              detail: 'Guided  ·  One movement at a time',
              selected: profile.mode == 'Guided',
              onTap: () => model.choose('mode', 'Guided'),
            ),
            SelectionRow(
              'I train regularly',
              detail: 'Classic  ·  All your sets in one list',
              selected: profile.mode == 'Classic',
              onTap: () => model.choose('mode', 'Classic'),
            ),
            const Heading('Your main goal'),
            const Choices([
              'Build strength',
              'Build a habit',
              'Learn technique',
            ], 'goal'),
            const SizedBox(height: 20),
            TextFormField(
              initialValue: profile.name,
              onChanged: (v) => model.choose('name', v.trim()),
              decoration: const InputDecoration(
                labelText: 'First name (optional)',
              ),
            ),
          ],
        ]),
      ),
      bottomNavigationBar: Dock(
        FilledButton(
          onPressed: showSetup
              ? model.enter
              : () => setState(() => showSetup = true),
          child: Text(showSetup ? 'Enter ${Brand.name}' : 'Get started'),
        ),
      ),
    );
  }
}

class Choices extends ConsumerWidget {
  final List<Object> options;
  final String field;
  const Choices(this.options, this.field, {super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(
      journalViewModelProvider.select((s) => s.profile),
    );
    final current = switch (field) {
      'weekly' => profile.weekly,
      'minutes' => profile.minutes,
      'mode' => profile.mode,
      'unit' => profile.unit,
      'goal' => profile.goal,
      _ => profile.theme,
    };
    if (field == 'weekly') {
      return Row(
        children: [
          for (final option in options)
            Expanded(
              child: Semantics(
                selected: current == option,
                button: true,
                child: GestureDetector(
                  onTap: () => ref
                      .read(journalViewModelProvider.notifier)
                      .choose(field, option),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: context.motion,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: current == option
                          ? context.colors.primary
                          : context.colors.surfaceContainerHighest,
                    ),
                    child: Text(
                      '$option',
                      style: Brand.small.copyWith(
                        color: current == option
                            ? context.colors.onPrimary
                            : context.colors.primary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    }
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(
              '$option',
              style: Brand.small.copyWith(
                color: current == option
                    ? context.colors.onPrimary
                    : context.colors.primary,
              ),
            ),
            selected: current == option,
            onSelected: (_) => ref
                .read(journalViewModelProvider.notifier)
                .choose(field, option),
          ),
      ],
    );
  }
}
