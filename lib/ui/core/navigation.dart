import 'dart:math' as math;

import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:material_ui/material_ui.dart';

import 'design.dart';

class TabShell extends StatefulWidget {
  const TabShell({super.key, required this.pages});
  final List<Widget> pages;

  @override
  State<TabShell> createState() => _TabShellState();
}

class _TabShellState extends State<TabShell> {
  int _index = 0;
  bool _compact = false;

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification.depth != 0 || metrics.axis != Axis.vertical) return false;

    // Ignore momentum and edge bounce when deciding whether to hide labels.
    var compact = _compact;
    if (notification is UserScrollNotification) {
      switch (notification.direction) {
        case ScrollDirection.forward:
          compact = false;
        case ScrollDirection.reverse:
          compact = metrics.extentAfter > 0;
        case ScrollDirection.idle:
          if (metrics.extentBefore == 0) compact = false;
      }
    } else if (notification is ScrollUpdateNotification &&
        metrics.extentBefore == 0) {
      compact = false;
    }
    if (_compact != compact) setState(() => _compact = compact);
    return false;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: IndexedStack(index: _index, children: widget.pages),
    ),
    bottomNavigationBar: TabStrip(
      index: _index,
      compact: _compact,
      select: (index) => setState(() {
        _index = index;
        _compact = false;
      }),
    ),
  );
}

class TabStrip extends StatelessWidget {
  const TabStrip({
    super.key,
    required this.index,
    required this.select,
    required this.compact,
  });
  final int index;
  final ValueChanged<int> select;
  final bool compact;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, 440.0);
        // Keep the list's bottom inset stable throughout the transition.
        return SizedBox(
          height: 72,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: compact ? 0 : 1),
              duration: context.motion,
              curve: Curves.easeOutCubic,
              builder: (context, expansion, _) {
                final narrow = math.min(width, 244.0);
                return Material(
                  color: context.colors.surfaceContainer,
                  shadowColor: const Color(0x55000000),
                  elevation: 8,
                  shape: StadiumBorder(
                    side: BorderSide(color: context.colors.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: SizedBox(
                    width: narrow + (width - narrow) * expansion,
                    height: 56 + 16 * expansion,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          for (final (i, name) in Brand.tabs.indexed)
                            Expanded(
                              child: _TabButton(
                                name: name,
                                icon: Brand.icons[i],
                                selected: index == i,
                                expansion: expansion,
                                onTap: () => select(i),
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
        );
      },
    ),
  );
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.name,
    required this.icon,
    required this.selected,
    required this.expansion,
    required this.onTap,
  });
  final String name;
  final IconData icon;
  final bool selected;
  final double expansion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    label: name,
    onTap: onTap,
    excludeSemantics: true,
    child: Material(
      color: selected ? accent.withValues(alpha: .16) : Colors.transparent,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? context.colors.secondary : context.muted,
            ),
            if (expansion > 0)
              Opacity(
                opacity: expansion,
                child: SizedBox(
                  height: 20 * expansion,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? context.colors.primary
                            : context.muted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
