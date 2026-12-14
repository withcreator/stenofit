import 'surface.dart';

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'package:stenofit/ui/features/anatomy/view/rig.dart';
import 'package:stenofit/ui/core/design.dart';

class Viewer extends StatefulWidget {
  const Viewer({
    super.key,
    required this.select,
    this.selected,
    this.recent = const {},
    this.height = 320,
    this.expand,
    this.compact = false,
    this.inlineFilter = false,
  });
  final ValueChanged<String> select;
  final String? selected;
  final Set<String> recent;
  final double height;
  final VoidCallback? expand;
  final bool compact, inlineFilter;
  @override
  State<Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<Viewer> {
  static const _rear = {
    'upper',
    'lat',
    'lower',
    'trap',
    'tri',
    'glute',
    'ham',
    'calf',
  };
  late double yaw = _rear.contains(widget.selected) ? pi : 0;
  double zoom = 1, start = 1;
  String? _picked;
  @override
  void didUpdateWidget(Viewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected != oldWidget.selected &&
        widget.selected != null &&
        widget.selected != _picked) {
      yaw = _rear.contains(widget.selected) ? pi : 0;
      pan = Offset.zero;
      zoom = 1;
    }
    _picked = null;
  }

  Offset pan = Offset.zero;
  bool activity = false;
  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final surface = AnatomySurface(yaw, activity ? widget.recent : {?selected});
    final chooser = DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        style: Brand.label.copyWith(color: context.colors.primary),
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        isExpanded: true,
        alignment: Alignment.center,
        itemHeight: null,
        value: selected,
        hint: Text(
          widget.compact ? 'Muscle explorer' : 'Choose a muscle',
          style: Brand.label.copyWith(color: context.colors.primary),
        ),
        items: [
          for (final m in muscles.entries)
            DropdownMenuItem(
              value: m.key,
              child: Text(
                m.value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (v) {
          if (v != null) {
            setState(() => activity = false);
            widget.select(v);
          }
        },
      ),
    );
    return Column(
      children: [
        if (widget.compact && !widget.inlineFilter) chooser,
        SizedBox(
          height: widget.height,
          child: Stack(
            children: [
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, box) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    // Vertical swipes over the inline model scroll the library.
                    onHorizontalDragUpdate: widget.inlineFilter
                        ? (d) => setState(() => yaw += d.delta.dx * .017)
                        : null,
                    onScaleStart: widget.inlineFilter
                        ? null
                        : (_) => start = zoom,
                    onScaleUpdate: widget.inlineFilter
                        ? null
                        : (d) => setState(() {
                            yaw += d.focalPointDelta.dx * .017;
                            zoom = (start * d.scale).clamp(1, 3);
                            pan = Offset(
                              0,
                              (pan.dy + d.focalPointDelta.dy).clamp(
                                -widget.height * (zoom - 1) / 2,
                                widget.height * (zoom - 1) / 2,
                              ),
                            );
                          }),
                    onTapUp: (d) {
                      final id = surface.pickAt(
                        (d.localPosition -
                                box.biggest.center(Offset.zero) -
                                pan) /
                            (zoom * widget.height / 210),
                      );
                      if (id != null) {
                        setState(() => activity = false);
                        _picked = id;
                        widget.select(id);
                      }
                    },
                    child: ClipRect(
                      child: Transform.translate(
                        offset: pan,
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey(selected),
                          tween: Tween(begin: selected == null ? 1 : 0, end: 1),
                          duration: context.motion,
                          builder: (context, value, child) => CustomPaint(
                            painter: AnatomyPainter(
                              surface,
                              zoom,
                              focus: value,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.expand != null)
                Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    tooltip: 'Expand anatomy',
                    onPressed: widget.expand,
                    icon: const Icon(Icons.open_in_full_rounded, size: 20),
                  ),
                ),
            ],
          ),
        ),
        if (!widget.compact)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                tooltip: 'Reset camera',
                onPressed: () => setState(() {
                  yaw = 0;
                  zoom = 1;
                  pan = Offset.zero;
                }),
                icon: const Icon(Icons.center_focus_strong),
              ),
              IconButton(
                tooltip: 'Activity • past 7 days',
                onPressed: () => setState(() => activity = !activity),
                icon: Icon(
                  activity
                      ? Icons.local_fire_department
                      : Icons.local_fire_department_outlined,
                  color: activity ? context.colors.secondary : null,
                ),
              ),
            ],
          ),
        if (activity)
          Text(
            widget.recent.isEmpty
                ? 'No sets in the last 7 days'
                : 'Trained in the last 7 days',
          ),
        if (widget.inlineFilter && selected != null)
          Center(
            child: TextButton.icon(
              onPressed: () => widget.select(selected),
              icon: const Icon(Icons.close_rounded, size: 16),
              label: Text(muscles[selected]!),
              style: TextButton.styleFrom(
                foregroundColor: context.colors.secondary,
              ),
            ),
          ),
        if (!activity && selected == null)
          const Caption('Drag to rotate  ·  Tap a muscle'),
        if (!widget.compact) chooser,
      ],
    );
  }
}

class Demo extends StatefulWidget {
  const Demo(this.exercise, {super.key});
  final String exercise;
  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  bool? reduced;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final value = MediaQuery.disableAnimationsOf(context);
    if (reduced == value) return;
    reduced = value;
    if (value) {
      controller.stop();
      controller.value = .35;
    } else {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.bottomRight,
    children: [
      RepaintBoundary(
        child: AnimatedBuilder(
          animation: controller,
          builder: (context, child) => CustomPaint(
            size: const Size(double.infinity, 260),
            painter: RigPainter(
              body(
                widget.exercise == 'press' ? 0.35 : 1.04,
                move: widget.exercise,
                t: controller.value,
              ),
              {},
              widget.exercise == 'press'
                  ? 0.83
                  : widget.exercise == 'push'
                  ? 0.86
                  : .94,
            ),
          ),
        ),
      ),
      IconButton(
        tooltip: 'Play or pause',
        onPressed: () => setState(() {
          if (controller.isAnimating) {
            controller.stop();
          } else {
            controller.repeat();
          }
        }),
        icon: Icon(
          controller.isAnimating
              ? Icons.pause_circle_outline_rounded
              : Icons.play_circle_outline_rounded,
        ),
      ),
    ],
  );
}
