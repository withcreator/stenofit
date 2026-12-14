import 'package:stenofit/ui/features/anatomy/view/surface.dart';

import 'dart:ui';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stenofit/ui/features/anatomy/view/rig.dart';

void main() {
  test('render motion contact sheet', () async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawColor(const Color(0xfff6f5f2), BlendMode.src);
    var i = 0;
    for (final m in ['', 'curl', 'press', 'squat', 'row', 'push']) {
      for (final t in [0.0, 0.5]) {
        canvas.save();
        canvas.translate(t * 500, i * 290.0);
        if (m.isEmpty) {
          AnatomyPainter(
            AnatomySurface(t * 6.28, {'pec', 'upper'}),
            .94,
          ).paint(canvas, const Size(250, 290));
        } else {
          RigPainter(
            body(m == 'press' ? 0.35 : 1.04, move: m, t: t),
            {'pec'},
            m == 'press'
                ? 0.83
                : m == 'push'
                ? 0.86
                : .94,
          ).paint(canvas, const Size(250, 290));
        }
        canvas.restore();
      }
      i++;
    }
    final image = await recorder.endRecording().toImage(500, 1740);
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    File('build/contact.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
