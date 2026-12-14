import 'package:stenofit/ui/core/widgets.dart';
import 'package:stenofit/domain/models/catalog.dart';

class EquipmentPage extends ConsumerWidget {
  const EquipmentPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final diary = ref.watch(journalViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Equipment')),
      body: StackList([
        const Heading('Where do you train?', large: true),
        const Caption(
          'Your profile filters exercises and suggests compatible routines.',
        ),
        const SizedBox(height: 20),
        for (final kit in diary.kits)
          ListTile(
            leading: Icon(
              diary.kit.id == kit.id
                  ? Icons.check_circle
                  : Icons.circle_outlined,
              color: diary.kit.id == kit.id ? accent : context.muted,
            ),
            title: Text(kit.title),
            subtitle: Text(
              [
                'Bodyweight',
                for (final key in kit.gear) equipment[key]!,
              ].join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () {
              ref
                  .read(journalViewModelProvider.notifier)
                  .choose('profile', kit.id);
              Navigator.pop(context);
            },
            trailing: IconButton(
              tooltip: 'Customize',
              onPressed: () => open(context, EditGear(kit)),
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
          ),
      ]),
      bottomNavigationBar: Dock(
        FilledButton.icon(
          onPressed: () => open(context, const EditGear(null)),
          icon: const Icon(Icons.add),
          label: const Text('New profile'),
        ),
      ),
    );
  }
}

class EditGear extends ConsumerStatefulWidget {
  final Kit? source;
  const EditGear(this.source, {super.key});
  @override
  ConsumerState<EditGear> createState() => _GearState();
}

class _GearState extends ConsumerState<EditGear> {
  late String name = widget.source?.title ?? '';
  late final selected = <String>{...?widget.source?.gear};
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My equipment')),
    body: StackList([
      TextFormField(
        initialValue: name,
        decoration: const InputDecoration(labelText: 'Profile name'),
        onChanged: (v) => name = v,
      ),
      const Heading('Available equipment'),
      const Caption('Bodyweight is always included.'),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final entry in equipment.entries)
            FilterChip(
              label: Text(
                entry.value,
                style: Brand.small.copyWith(
                  color: selected.contains(entry.key)
                      ? context.colors.onPrimary
                      : context.colors.primary,
                ),
              ),
              selected: selected.contains(entry.key),
              onSelected: (v) => setState(
                () => v ? selected.add(entry.key) : selected.remove(entry.key),
              ),
            ),
        ],
      ),
    ]),
    bottomNavigationBar: Dock(
      FilledButton(
        onPressed: () {
          if (name.trim().isEmpty) {
            notice(context, 'Enter a name');
            return;
          }
          ref
              .read(journalViewModelProvider.notifier)
              .saveKit(widget.source, name, selected);
          Navigator.pop(context);
        },
        child: const Text('Save and activate'),
      ),
    ),
  );
}
