import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart' show Vector3;

const muscles = {
  'pec': 'Chest',
  'upper': 'Upper back',
  'lat': 'Latissimus dorsi',
  'lower': 'Lower back',
  'delt': 'Shoulders',
  'trap': 'Trapezius',
  'bi': 'Biceps',
  'tri': 'Triceps',
  'arm': 'Forearms',
  'abs': 'Abdominals',
  'side': 'Obliques',
  'quad': 'Quadriceps',
  'ham': 'Hamstrings',
  'glute': 'Glutes',
  'calf': 'Calves',
  'inner': 'Hip adductors',
};
const accent = Color(0xffff7849);
typedef Point3 = Vector3;

/// Project a solid of revolution onto the orthographic camera plane.
class Solid {
  Solid(this.id, this.center, this.depth, this.angle, this.radius, this.length);
  final String id;
  final Offset center;
  final double depth, angle, radius, length;
  bool contains(Offset p) {
    final d = p - center;
    final x = d.dx * cos(angle) + d.dy * sin(angle);
    final y = d.dy * cos(angle) - d.dx * sin(angle);
    return x * x / (length * length) + y * y / (radius * radius) <= 1;
  }
}

List<Solid> body(double yaw, {String move = '', double t = 0}) {
  final parts = <Solid>[];
  final c = cos(yaw), s = sin(yaw);
  void bone(
    String id,
    Point3 a,
    Point3 b,
    double radius, [
    double overlap = .55,
  ]) {
    if (move.isEmpty &&
        c < -.45 &&
        const {'pec', 'abs', 'inner', 'bi'}.contains(id)) {
      return;
    }
    if (move.isEmpty &&
        c > .45 &&
        const {
          'upper',
          'trap',
          'lat',
          'lower',
          'tri',
          'ham',
          'glute',
        }.contains(id)) {
      return;
    }
    final m = (a + b) * .5, v = (b - a) * .5;
    final x = v.x * c + v.z * s;
    final depth = m.z * c - m.x * s;
    final l = v.length + radius * overlap;
    final extent = v.length == 0
        ? radius
        : sqrt(
            radius * radius +
                (l * l - radius * radius) * (x * x + v.y * v.y) / v.length2,
          );
    parts.add(
      Solid(
        id,
        Offset(
          m.x * c + m.z * s,
          m.y +
              switch (move) {
                'press' => 13,
                'push' => -44,
                'row' => -20,
                _ => 0,
              },
        ),
        depth,
        atan2(v.y, x),
        radius,
        extent,
      ),
    );
  }

  void oval(
    String id,
    double x,
    double y,
    double z,
    double w,
    double h, [
    double lean = 0,
  ]) {
    final a = Point3(x, y, z), d = Point3(lean, h, 0);
    bone(id, a - d, a + d, w, 0);
  }

  const width = 22.0, hip = 10.0;
  final u = .5 - .5 * cos(2 * pi * t);
  final squat = move == 'squat', row = move == 'row', push = move == 'push';
  final shin = squat
          ? 0.46 * u
          : row
          ? 0.14
          : 0.0,
      thigh = squat
          ? 1.38 * u
          : row
          ? 0.35
          : 0.0;
  final bend = row
      ? 1.02
      : squat
      ? 0.65 * u
      : 0.0;
  Point3 axis(double a) => Point3(0, -cos(a), sin(a));
  final ankle = Point3(0, 89, 0);
  final knee = ankle + axis(shin) * 44;
  final pelvis = knee + axis(-thigh) * 44;
  final spine = push ? axis(1.21 + .245 * u) : axis(bend);
  final base = push ? Point3(0, 74, -92) + spine * 88 : pelvis;
  final shoulder = base + spine * 56;
  bone('', shoulder, shoulder + spine * 15, 6);
  bone('', shoulder + spine * 18, shoulder + spine * 33, 9.5, .52);
  bone('', base, base + spine * 33, hip + 3);
  bone('', base + spine * 29, shoulder, width * .8);
  for (final sign in [-1.0, 1.0]) {
    Point3 lateral(double x) => Point3(sign * x, 0, 0);
    final a = shoulder + lateral(width);
    final h = base + lateral(hip);
    final k = push ? h - spine * 44 : knee + lateral(hip + 2);
    final foot = push ? h - spine * 88 : ankle + lateral(hip + 3);
    bone('', foot, foot + Point3(0, push ? 10 : 5, push ? -4 : 11), 5);
    bone('calf', k, foot, 5);
    bone('calf', k, k + (foot - k) * .63, 7);
    bone('quad', h, k, 9);
    bone('', k, k, 6);
    bone('', shoulder + spine * 3, a, 7);
    bone('delt', a + spine * 2, a - spine * 6, 7.6);
    var elbow = a + Point3(sign * 9, 31, 0);
    var hand = elbow + Point3(sign * 8, 29, 3);
    if (move == '') {
      final w = width / 2;
      bone(
        'pec',
        Point3(sign * 1, -45, 12),
        Point3(sign * (width - 1), -48, 11),
        8.4,
        0,
      );
      oval('trap', sign * 7, -55, -10, 5, 8, sign * 8);
      oval('upper', sign * 10, -43, -13, 8, 10, -sign * 3);
      oval('lat', sign * (w + 2), -30, -9, 6, 14, -sign * 4);
      oval('lower', sign * 5, -17, -11, 5, 14);
      for (var i = 0; i < 4; i++) {
        oval('abs', sign * 4.3, -32 + i * 8, 14, 4, 4);
      }
      oval('side', sign * 12, -20, 8, 4, 15, -sign * 2);
      oval('glute', sign * 8, 3, -10, 10, 12);
      oval('inner', sign * (hip - 6), 18, 5, 4, 14, sign * 2);
      oval('ham', sign * (hip + 1), 26, -6, 7, 19, sign);
      oval('quad', sign * (hip + 3), 21, 6, 7, 20, sign);
      oval('calf', sign * (hip + 3), 63, -5, 6, 14);
      oval('bi', sign * (width + 5), -37, 4, 5.6, 13, sign * 3);
      oval('tri', sign * (width + 5), -37, -4, 6, 14, sign * 3);
    } else {
      if (move == 'curl') {
        hand = elbow + axis(3.04 - 2.37 * u) * 30;
      }
      if (move == 'press') {
        elbow =
            a + lateral(30 * cos(1.36 * u)) + Point3(0, -30 * sin(1.36 * u), 0);
        hand = elbow + axis(.1) * 30;
      }
      if (row) {
        elbow = a + axis(pi + 1.5 * u) * 31;
        hand = elbow + Point3(0, 29, 0);
      }
      if (squat) {
        elbow = a + Point3(0, 0, 31);
        hand = elbow + Point3(0, 0, 29);
      }
      if (push) {
        hand = Point3(a.x, 83, 43);
        final d = hand - a;
        elbow =
            a +
            d * .5 +
            Point3(0, d.z, -d.y).normalized() *
                sqrt(max(0, 961 - d.length2 / 4));
      }
      if (!squat && !push) {
        for (final end in [-1.0, 1.0]) {
          final p = hand + lateral(end * 8);
          bone('weight', p, p, 6);
        }
      }
    }
    bone('bi', a, elbow, 5.2);
    bone('arm', elbow, hand, 4.6);
    bone('arm', elbow, elbow + (hand - elbow) * .56, 5.1);
    bone('', hand, hand + Point3(0, move.isEmpty ? 7 : 1, 0), 4.4);
  }
  // Keep the joint layering stable at exact front and back angles.
  final order = parts.asMap().map((i, p) => MapEntry(p, i));
  return parts..sort((a, b) {
    final depth = (a.depth * 10000).round().compareTo(
      (b.depth * 10000).round(),
    );
    return depth != 0 ? depth : order[a]!.compareTo(order[b]!);
  });
}

String? pick(List<Solid> parts, Offset p) {
  for (final part in parts.reversed) {
    if (!part.contains(p)) continue;
    if (muscles.containsKey(part.id)) return part.id;
  }
  return null;
}

class RigPainter extends CustomPainter {
  RigPainter(this.parts, this.highlights, this.zoom, {this.focus = 1});
  final double focus;
  final List<Solid> parts;
  final Set<String> highlights;
  final double zoom;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    canvas.translate(size.width / 2, size.height / 2);
    final scale = size.height / 210 * zoom;
    canvas.scale(scale);
    final paint = Paint();
    final floor = parts.map((p) => p.center.dy + p.radius).reduce(max);

    canvas.save();
    canvas.translate(0, floor);
    canvas.scale(1, .12);
    paint.shader = const RadialGradient(
      colors: [Color(0x380f110f), Color(0x000f110f)],
    ).createShader(const Rect.fromLTWH(-44, -44, 88, 88));
    canvas.drawCircle(Offset.zero, 44, paint);
    canvas.restore();
    for (final part in parts) {
      canvas.save();
      canvas.translate(part.center.dx, part.center.dy);
      canvas.rotate(part.angle);
      canvas.scale(part.length, part.radius);
      final hot = highlights.contains(part.id);
      paint.shader = RadialGradient(
        center: Alignment(
          -.28 * cos(part.angle) - .38 * sin(part.angle),
          .28 * sin(part.angle) - .38 * cos(part.angle),
        ),
        radius: .92,
        colors: part.id == 'weight'
            ? [Colors.blueGrey, Colors.black]
            : hot
            ? [
                Color.lerp(
                  const Color(0xffe6e5df),
                  const Color(0xffffac7f),
                  focus,
                )!,
                Color.lerp(const Color(0xffbfc0bb), accent, focus)!,
                Color.lerp(
                  const Color(0xff666967),
                  const Color(0xffc44818),
                  focus,
                )!,
              ]
            : [
                const Color(0xffedeee9),
                const Color(0xffb6b9b5),
                const Color(0xff686d6b),
              ],
      ).createShader(const Rect.fromLTWH(-1, -1, 2, 2));
      if (const {'pec', 'abs', 'upper', 'glute'}.contains(part.id)) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-1, -1, 2, 2),
            const Radius.circular(.72),
          ),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, 1, paint);
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(RigPainter old) =>
      focus != old.focus ||
      parts != old.parts ||
      zoom != old.zoom ||
      highlights.length != old.highlights.length ||
      !highlights.containsAll(old.highlights);
}
