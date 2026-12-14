import 'package:stenofit/ui/core/widgets.dart';

import '../view_model/today.dart';

class WeekStrip extends ConsumerWidget {
  const WeekStrip({
    super.key,
    required this.day,
    required this.today,
    required this.select,
  });
  final DateTime day, today;
  final ValueChanged<DateTime> select;

  DateTime _shift(int days) => DateTime(day.year, day.month, day.day + days);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendar = ref.watch(workoutCalendarProvider);
    final dates = MaterialLocalizations.of(context);
    final start = _shift(1 - day.weekday);
    final same = day == today;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: day,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2200),
                  );
                  if (picked != null && context.mounted) select(picked);
                },
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          dates.formatMonthYear(day),
                          style: Brand.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(Icons.keyboard_arrow_down_rounded, size: 19),
                    ],
                  ),
                ),
              ),
            ),
            if (!same)
              TextButton(
                onPressed: () => select(today),
                child: const Text('Today'),
              ),
            IconButton(
              tooltip: 'Previous week',
              onPressed: () => select(_shift(-7)),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            IconButton(
              tooltip: 'Next week',
              onPressed: () => select(_shift(7)),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        GestureDetector(
          onHorizontalDragEnd: (details) {
            final speed = details.primaryVelocity ?? 0;
            if (speed.abs() > 60) select(_shift(speed < 0 ? 7 : -7));
          },
          child: Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final date = DateTime(
                        start.year,
                        start.month,
                        start.day + i,
                      );
                      final selected = date == day;
                      final done = calendar.finished(date).isNotEmpty;
                      final planned = calendar.scheduled(date).isNotEmpty;
                      final ink = selected ? Brand.ink : context.colors.primary;
                      return Semantics(
                        button: true,
                        selected: selected,
                        label:
                            "${dates.formatFullDate(date)}${done ? ', completed' : ''}${planned ? ', planned' : ''}",
                        excludeSemantics: true,
                        onTap: () => select(date),
                        child: InkWell(
                          key: ValueKey(dayKey(date)),
                          onTap: () => select(date),
                          borderRadius: BorderRadius.circular(14),
                          child: AnimatedContainer(
                            duration: context.motion,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              color: selected
                                  ? accent
                                  : date == today
                                  ? context.colors.surfaceContainerHighest
                                  : Colors.transparent,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  dates.narrowWeekdays[date.weekday % 7],
                                  style: Brand.small.copyWith(
                                    fontSize: 12,
                                    color: selected ? ink : context.muted,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${date.day}',
                                    style: Brand.label.copyWith(color: ink),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  height: 6,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (done) _Dot(color: ink),
                                      if (done && planned)
                                        const SizedBox(width: 3),
                                      if (planned)
                                        _Dot(
                                          color: selected
                                              ? ink
                                              : context.colors.secondary,
                                          outline: true,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, this.outline = false});
  final Color color;
  final bool outline;
  @override
  Widget build(BuildContext context) => Container(
    width: 6,
    height: 6,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: outline ? null : color,
      border: Border.all(width: 1.5, color: color),
    ),
  );
}
