import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:stenofit/ui/features/anatomy/view/rig.dart';

void main() {
  test('rotation, picking, motion and display list timing', () {
    final before = ProcessInfo.currentRss;
    final watch = Stopwatch()..start();
    body(0);
    final load = watch.elapsedMicroseconds;

    final found = <String>{};
    for (final angle in [0.0, 3.14159]) {
      final parts = body(angle);
      for (var i = -45; i < 45; i += 2) {
        for (var j = -60; j < 85; j += 2) {
          final id = pick(parts, Offset(i.toDouble(), j.toDouble()));
          if (id != null) found.add(id);
        }
      }
    }
    expect(found, containsAll(muscles.keys));
    watch.reset();
    for (var i = 0; i < 300; i++) {
      final recorder = PictureRecorder();
      RigPainter(body(i * .02), {
        'pec',
      }, 1).paint(Canvas(recorder), const Size(320, 400));
      recorder.endRecording().dispose();
    }
    // ignore: avoid_print
    print(
      'load $load us, record ${watch.elapsedMicroseconds / 300} us, RSS delta ${ProcessInfo.currentRss - before}',
    );
    for (final m in ['curl', 'press', 'squat', 'row', 'push']) {
      for (var i = 0; i <= 30; i++) {
        expect(
          body(
            .9,
            move: m,
            t: i / 30,
          ).every((p) => p.length.isFinite && p.center.isFinite),
          isTrue,
        );
      }
    }
  });
}
