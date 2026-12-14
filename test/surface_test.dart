import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:stenofit/ui/features/anatomy/view/rig.dart' show muscles;
import 'package:stenofit/ui/features/anatomy/view/surface.dart';

void main() {
  test('Both sides expose all training groups', () {
    final hits = <String>{};
    for (final yaw in [0.0, pi]) {
      final surface = AnatomySurface(yaw, {});
      expect(surface.pickAt(const Offset(90, 10)), isNull);
      for (var x = -46.0; x <= 46; x += 3) {
        for (var y = -65.0; y <= 84; y += 3) {
          final id = surface.pickAt(Offset(x, y));
          if (id != null) hits.add(id);
        }
      }
    }
    expect(hits, unorderedEquals(muscles.keys));
  });
}
