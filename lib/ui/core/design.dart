import 'package:material_ui/material_ui.dart';
import 'package:stenofit/ui/features/anatomy/view/rig.dart' show accent;
export 'package:stenofit/ui/features/anatomy/view/rig.dart' show accent;

abstract final class Brand {
  static const name = 'StenoFit',
      slogan = 'Every rep counts.',
      image = 'assets/steno.png';
  static const tabs = ['Today', 'Exercises', 'Train', 'Progress'];
  static const icons = [
    Icons.wb_sunny_outlined,
    Icons.grid_view_rounded,
    Icons.fitness_center_rounded,
    Icons.bar_chart_rounded,
  ];
  static const ink = Color(0xff191a19), paper = Color(0xfff8f8f5);
  static const gutter = 24.0, unit = 8.0, corner = 14.0;
  static const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(corner)),
  );
  static const fig = [FontFeature.tabularFigures()];
  static const title = TextStyle(
    fontSize: 34,
    height: 1.09,
    letterSpacing: -1.35,
    fontWeight: FontWeight.w700,
  );
  static const display = TextStyle(
    fontSize: 42,
    height: 1.04,
    letterSpacing: -1.9,
    fontWeight: FontWeight.w800,
    fontFeatures: fig,
  );
  static const section = TextStyle(
    fontSize: 21,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -.65,
  );
  static const label = TextStyle(
    fontSize: 16,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -.32,
  );
  static const small = TextStyle(
    fontSize: 14,
    height: 1.38,
    letterSpacing: -.12,
  );
  static const eyebrow = TextStyle(
    fontSize: 11,
    height: 1.35,
    letterSpacing: 1.45,
    fontWeight: FontWeight.w700,
  );
  static const numeric = TextStyle(
    fontSize: 18,
    fontFeatures: fig,
    fontWeight: FontWeight.w600,
  );
  static ThemeData theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final canvas = dark ? const Color(0xff151615) : paper;
    final text = dark ? paper : ink;
    final surface = dark ? const Color(0xff222421) : Colors.white;
    final soft = dark ? const Color(0xff2b2d2b) : const Color(0xffedeee9);
    final muted = dark ? const Color(0xffb5b7b2) : const Color(0xff646761);
    final scheme = ColorScheme.fromSeed(seedColor: ink, brightness: brightness)
        .copyWith(
          surface: canvas,
          onSurface: text,
          onSurfaceVariant: muted,
          primary: text,
          onPrimary: canvas,
          secondary: dark ? accent : const Color(0xffac3910),
          surfaceContainer: surface,
          surfaceContainerLow: surface,
          surfaceContainerHighest: soft,
          outlineVariant: dark
              ? const Color(0xff373936)
              : const Color(0xffdedfda),
          surfaceTint: Colors.transparent,
        );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: canvas,
      textTheme: TextTheme(
        bodyMedium: const TextStyle(
          fontSize: 16,
          height: 1.42,
          letterSpacing: -.18,
        ),
        titleMedium: label,
        titleLarge: section,
        bodySmall: small.copyWith(color: muted),
        headlineLarge: title,
        displaySmall: display,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: text,
        titleTextStyle: label.copyWith(color: text, fontSize: 18),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: ink,
          shape: shape,
          minimumSize: const Size(0, 54),
          textStyle: label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: shape,
          backgroundColor: soft,
          side: BorderSide.none,
          minimumSize: const Size(0, 50),
          textStyle: label,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: label,
          minimumSize: const Size(44, 48),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: soft,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: soft,
        hintStyle: small.copyWith(color: muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(corner),
          borderSide: BorderSide.none,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: soft,
        selectedColor: text,
        side: BorderSide.none,
        shape: shape,
        showCheckmark: false,
        labelStyle: WidgetStateTextStyle.resolveWith(
          (states) => small.copyWith(
            fontWeight: FontWeight.w600,
            color: states.contains(WidgetState.selected) ? canvas : text,
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.zero,
        titleTextStyle: label.copyWith(color: text),
        subtitleTextStyle: small.copyWith(color: muted),
        minVerticalPadding: 12,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: .6,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
    );
  }
}

extension Look on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  Color get muted => colors.onSurfaceVariant;
  Duration get motion => MediaQuery.disableAnimationsOf(this)
      ? Duration.zero
      : const Duration(milliseconds: 260);
}

class Steno extends StatelessWidget {
  final double size;
  const Steno(this.size, {super.key});
  @override
  Widget build(BuildContext context) => Center(
    child: Image.asset(
      Brand.image,
      height: size,
      width: size,
      fit: BoxFit.contain,
      semanticLabel: 'Steno flexing',
    ),
  );
}

class StackList extends StatelessWidget {
  final List<Widget> children;
  const StackList(this.children, {super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 660),
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            24,
            12,
            24,
            32 + MediaQuery.paddingOf(context).bottom,
          ),
          children: children,
        ),
      ),
    ),
  );
}

class Heading extends StatelessWidget {
  final String value;
  final bool large;
  const Heading(this.value, {super.key, this.large = false});
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: EdgeInsets.only(top: large ? 8 : 24, bottom: 12),
      child: Text(value, style: large ? Brand.title : Brand.section),
    ),
  );
}

class Caption extends StatelessWidget {
  final String value;
  const Caption(this.value, {super.key});
  @override
  Widget build(BuildContext context) =>
      Text(value, style: Brand.small.copyWith(color: context.muted));
}

class Kicker extends StatelessWidget {
  final String value;
  const Kicker(this.value, {super.key});
  @override
  Widget build(BuildContext context) => Text(
    value.toUpperCase(),
    style: Brand.eyebrow.copyWith(color: context.muted),
  );
}

class Surface extends StatelessWidget {
  final Widget child;
  const Surface(this.child, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainer,
      borderRadius: BorderRadius.circular(Brand.corner),
    ),
    child: child,
  );
}

class Dock extends StatelessWidget {
  final Widget child;
  const Dock(this.child, {super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: child,
    ),
  );
}

class SelectionRow extends StatelessWidget {
  final String title;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;
  const SelectionRow(
    this.title, {
    super.key,
    this.detail,
    required this.onTap,
    required this.selected,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? context.colors.primary
            : context.colors.surfaceContainer,
        shape: Brand.shape,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          shape: Brand.shape,
          onTap: onTap,
          title: Text(
            title,
            style: Brand.label.copyWith(
              color: selected
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          subtitle: detail == null
              ? null
              : Text(
                  detail!,
                  style: Brand.small.copyWith(
                    color: selected ? context.colors.onPrimary : context.muted,
                  ),
                ),
          trailing: Icon(
            selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: selected ? accent : context.muted,
          ),
        ),
      ),
    ),
  );
}

Future<T?> open<T>(BuildContext context, Widget screen) =>
    Navigator.push<T>(context, MaterialPageRoute(builder: (_) => screen));
void notice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
Future<bool> confirm(
  BuildContext context,
  String question, {
  String action = 'Continue',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
