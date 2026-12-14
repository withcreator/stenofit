import 'dart:ui';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stenofit/ui/features/anatomy/view/surface.dart';

void main() {
  test('anatomy lighting and rotation', () async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder)
      ..drawColor(const Color(0xfffafafa), BlendMode.src);
    for (final (i, angle) in [0.0, 0.0, .62, 3.14159].indexed) {
      AnatomyPainter(
        AnatomySurface(angle, i == 1 ? {'pec'} : {}),
        1,
      ).paint(canvas, const Size(250, 480));
      canvas.translate(250, 0);
    }
    final image = await recorder.endRecording().toImage(1000, 480);
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    File('build/anatomy.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
