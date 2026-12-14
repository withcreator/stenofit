import 'dart:ui' show ImageFilter;

import 'package:stenofit/ui/features/premium/view/paywall.dart';
import 'package:stenofit/ui/core/widgets.dart';

/// The blurred row is decorative. Only the upgrade action is interactive.
class LockedExercise extends StatelessWidget {
  const LockedExercise({super.key, required this.preview, this.remaining});
  final Widget preview;
  final int? remaining;

  @override
  Widget build(BuildContext context) {
    final count = remaining;
    void unlock() => offer(context, 'library');
    return Semantics(
      button: true,
      label: count == null
          ? 'Locked exercise. Unlock with Pro'
          : 'Unlock ${counted(count, 'exercise')} with Pro',
      onTap: unlock,
      excludeSemantics: true,
      child: InkWell(
        onTap: unlock,
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ExcludeFocus(
              child: IgnorePointer(
                child: ClipRect(
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: Opacity(opacity: .55, child: preview),
                  ),
                ),
              ),
            ),
            if (count != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.colors.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        color: accent,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Unlock with Pro',
                          style: Brand.label.copyWith(
                            color: context.colors.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.lock_outline_rounded,
                    size: 19,
                    color: context.muted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
