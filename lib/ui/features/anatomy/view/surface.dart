import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart';

/// Elliptic cross sections in the coordinate system of the articulated rig.
class _Ring {
  final double y, x, width, depth, z;
  const _Ring(this.y, this.x, this.width, this.depth, [this.z = 0]);
}

enum _Part { body, leg, arm, thumb, ear }

List<_Ring> _profile(_Part part) {
  const shoulder = 23.0;
  const hip = 10.1;
  return switch (part) {
    _Part.ear => const [
      _Ring(-84.5, 8.6, .6, .7),
      _Ring(-83.5, 8.9, 1.1, 1.8),
      _Ring(-81, 8.7, 1.1, 1.6),
      _Ring(-79, 8.4, .6, .8),
    ],
    _Part.thumb => [
      _Ring(2, shoulder + 16, 1.2, 1.6, 4),
      _Ring(4, shoulder + 15.6, 1.7, 1.8, 5),
      _Ring(7, shoulder + 14.2, 1.1, 1.3, 6),
      _Ring(9, shoulder + 14, .4, .6, 6),
    ],
    _Part.body => [
      const _Ring(-96, 0, 1, 1),
      const _Ring(-95, 0, 5, 5),
      const _Ring(-92, 0, 8, 9),
      const _Ring(-88, 0, 9, 10),
      const _Ring(-85, 0, 9, 10.5, .15),
      const _Ring(-84, 0, 8.9, 10.6, .3),
      const _Ring(-83, 0, 8.9, 10.55, .45),
      const _Ring(-82, 0, 8.8, 10.45, .6),
      const _Ring(-81, 0, 8.8, 10.3, .8),
      const _Ring(-80, 0, 8.6, 10.1, 1),
      const _Ring(-79, 0, 8.4, 9.8, 1.2),
      const _Ring(-78, 0, 7.9, 9.45, 1.45),
      const _Ring(-76, 0, 7.3, 8.6, 1.9),
      const _Ring(-75, 0, 6.6, 8.1, 2),
      const _Ring(-74, 0, 5.5, 7.5, 1.8),
      const _Ring(-73, 0, 5.1, 6.6, 1),
      const _Ring(-72, 0, 5.4, 6),
      const _Ring(-67, 0, 5.6, 6),
      const _Ring(-64, 0, 8, 7),
      _Ring(-62, 0, shoulder * .56, 8.7),
      _Ring(-60, 0, shoulder * .78, 10),
      _Ring(-59, 0, shoulder - 2, 10.4),
      _Ring(-57, 0, shoulder, 11),
      _Ring(-55, 0, shoulder, 12),
      _Ring(-51, 0, shoulder - .5, 14),
      _Ring(-48, 0, shoulder - 1, 14.8),
      _Ring(-46, 0, shoulder - 1.3, 14.9),
      _Ring(-42, 0, shoulder - 1.6, 14),
      _Ring(-40, 0, shoulder - 2.2, 12.5),
      _Ring(-38, 0, shoulder - 2.5, 12),
      _Ring(-35, 0, shoulder - 3.6, 12),
      _Ring(-32, 0, shoulder - 4.8, 11.5),
      _Ring(-29, 0, shoulder - 6, 11.4),
      _Ring(-26, 0, shoulder - 7, 10.8),
      _Ring(-23, 0, shoulder - 7.4, 10.9),
      _Ring(-20, 0, shoulder - 7.5, 10.5),
      _Ring(-17, 0, shoulder - 7.3, 10.9),
      _Ring(-13, 0, hip + 6, 11.4),
      _Ring(-8, 0, hip + 8, 12),
      _Ring(-2, 0, hip + 9, 13, -1),
      _Ring(3, 0, hip + 8, 12, -2),
      _Ring(8, 0, hip + 3, 10, -2),
      const _Ring(11, 0, 2, 4),
    ],
    _Part.leg => [
      _Ring(-6, hip, 6, 9),
      _Ring(0, hip, hip, 12),
      _Ring(6, hip, hip, 12),
      _Ring(12, hip + .6, hip + .1, 11),
      _Ring(16, hip + .9, hip + .1, 10.6),
      _Ring(19, hip + 1.1, hip - .2, 10),
      _Ring(24, hip + 1.8, 9.1, 9.7),
      _Ring(28, hip + 2.2, 8.3, 9),
      _Ring(32, hip + 2.6, 7.3, 8),
      _Ring(35, hip + 2.7, 6.8, 7.6),
      _Ring(37, hip + 2.6, 6.3, 7.1),
      _Ring(40, hip + 2.6, 5.7, 6.6, 1),
      _Ring(43, hip + 2.8, 5.9, 6.7, 1.4),
      _Ring(48, hip + 3, 5.6, 6),
      _Ring(54, hip + 3, 6.4, 7, -1),
      _Ring(58, hip + 3.1, 6.9, 8, -1.8),
      _Ring(61, hip + 3.3, 6.9, 8.1, -2),
      _Ring(65, hip + 3.7, 6.4, 7, -2),
      _Ring(71, hip + 4, 5.2, 5.7, -1),
      _Ring(81, hip + 4.4, 3.8, 4),
      _Ring(84, hip + 4.4, 3.3, 4),
      _Ring(86, hip + 4.4, 4, 4.2),
      _Ring(89, hip + 4.5, 4, 5, 1),
      _Ring(92, hip + 5.4, 4.6, 7, 3),
      _Ring(94, hip + 6.4, 5.4, 9.5, 5.5),
      _Ring(96, hip + 7, 5.9, 11.5, 7),
      _Ring(98, hip + 7, 5.6, 11, 7),
    ],
    _Part.arm => [
      _Ring(-60, shoulder - 1, 1.5, 2),
      _Ring(-59, shoulder - .5, 4, 5),
      _Ring(-57, shoulder, 6.2, 6.8),
      _Ring(-54, shoulder + .7, 7.6, 8),
      _Ring(-51, shoulder + 1.3, 8, 8.5),
      _Ring(-48, shoulder + 2, 7.6, 8.2),
      _Ring(-44, shoulder + 3, 6.8, 7.5),
      _Ring(-39, shoulder + 4.2, 7.2, 7.5),
      _Ring(-34, shoulder + 5.7, 6.6, 7),
      _Ring(-28, shoulder + 7, 4.9, 5.3),
      _Ring(-25, shoulder + 8, 4.8, 5),
      _Ring(-21, shoulder + 9.5, 5.9, 5.5),
      _Ring(-16, shoulder + 11.4, 5.7, 5.5),
      _Ring(-10, shoulder + 14, 4.6, 4.6),
      _Ring(-2, shoulder + 16, 3, 3.5, 1),
      _Ring(1, shoulder + 17, 3, 3.6, 2),
      _Ring(5, shoulder + 18, 3.8, 5, 2),
      _Ring(8, shoulder + 18, 3.8, 4.5, 2.5),
      _Ring(12, shoulder + 18.3, 3.3, 3.8, 3),
      _Ring(15, shoulder + 18, 2.7, 3, 3.6),
      _Ring(17, shoulder + 17.6, 1.5, 1.8, 4),
    ],
  };
}

/// Muscle boundaries follow the rotating surface, including the hidden side.
String _region(_Part part, double y, double lateral, double front) {
  if (part == _Part.ear || part == _Part.thumb) return "";
  if (part == _Part.arm) {
    if (y < -47 + lateral * 4) return 'delt';
    if (y < -26) return front > 0 ? 'bi' : 'tri';
    return y < 1 ? 'arm' : '';
  }
  if (part == _Part.leg) {
    if (y < 8 && front < 0) return 'glute';
    if (y < 39) {
      if (lateral < -.5 && y < 28) return 'inner';
      return front > -.12 ? 'quad' : 'ham';
    }
    return y >= 48 && y < 81 ? 'calf' : '';
  }
  final x = lateral.abs();
  if (y < -65) return '';
  if (front < 0) {
    if (y < -53 - x * 9) return 'trap';
    if (y < -39 - x * 6) return 'upper';
    if (y < -14 - x * 14) return x > .32 ? 'lat' : 'lower';
    return y < -8 ? 'lower' : 'glute';
  }
  if (y < -55 || (y < -40 && x > .88)) return '';
  if (y < -40) return 'pec';
  if (y > -7) return '';
  return x < .52 ? 'abs' : 'side';
}

class _Strip {
  final Offset a, b, c, d;
  final String region;
  final bool fabric;
  const _Strip(this.a, this.b, this.c, this.d, this.region, this.fabric);
  bool contains(Offset point) {
    if (point.dx < min(a.dx, b.dx) ||
        point.dx > max(c.dx, d.dx) ||
        point.dy < min(a.dy, c.dy) ||
        point.dy > max(b.dy, d.dy)) {
      return false;
    }
    bool inside(Offset from, Offset to) =>
        (to.dx - from.dx) * (point.dy - from.dy) >=
        (to.dy - from.dy) * (point.dx - from.dx);
    return inside(a, c) && inside(c, d) && inside(d, b) && inside(b, a);
  }
}

class _Layer {
  final faces = <_Strip>[];
  final light = <double>[];
  final coordinates = <double>[];

  void append(_Layer other) {
    faces.addAll(other.faces);
    light.addAll(other.light);
    coordinates.addAll(other.coordinates);
  }
}

/// Orthographic mesh. The visible half of each section is sampled in camera
/// space. The same quadrilaterals feed both the painter and hit testing.
class AnatomySurface {
  final _mesh = _Layer();
  final Set<String> _selected;
  final double _yaw;
  AnatomySurface(this._yaw, this._selected) {
    final turn = sin(_yaw);
    final near = turn > 0 ? -1.0 : 1.0;
    final foreground = _Layer();
    _drawUpperSide(-near, foreground: foreground);
    _limb(_Part.leg, -near);
    _limb(_Part.leg, near);
    _limb(_Part.body, 1);
    _mesh.append(foreground);
    _drawUpperSide(near);
  }

  void _drawUpperSide(double side, {_Layer? foreground}) {
    _limb(_Part.ear, side, foreground: foreground);
    final thumbInFront = 5 * cos(_yaw) + 4 * side * sin(_yaw) > 0;
    if (!thumbInFront) _limb(_Part.thumb, side);
    _limb(_Part.arm, side, foreground: foreground);
    if (thumbInFront) _limb(_Part.thumb, side);
  }

  String? pickAt(Offset point) {
    for (final face in _mesh.faces.reversed) {
      if (face.contains(point)) return face.region.isEmpty ? null : face.region;
    }
    return null;
  }

  // Bend the chest bands around the sternum, keeping the outer shoulder high.
  // The deformation lives on the rotating mesh so picks follow the contour.
  double _height(_Part part, double y, double longitude) {
    if (part == _Part.leg && y == 16) return y + 1.6 * cos(longitude);
    if (part != _Part.body || y < -61 || y > -32 || cos(longitude) < 0) {
      return y;
    }
    final x = sin(longitude).abs();
    final lower = (1 - (y + 40).abs() / 9).clamp(0, 1);
    final upper = (1 - (y + 55).abs() / 6).clamp(0, 1);
    final bend =
        lower * (1.4 - 10 * (x - .36) * (x - .36)) +
        upper * (2.5 - 6 * x + 1.5 * sin(4 * x));
    return y + bend * min(1.0, 3 * cos(longitude));
  }

  double _relief(_Part part, double y, double angle, double side) {
    final x = sin(angle) * side;
    final u = x.abs();
    final front = cos(angle) > 0;
    double groove(double t, double width) => exp(-t * t / (width * width));
    if (part == _Part.ear || part == _Part.thumb) return -6;
    if (part == _Part.arm) {
      if (y > 7) return -28 * groove(sin(5 * angle), .26);
      if (y < -44) {
        return 18 * groove(y + 53, 5) -
            25 * groove(y + 46 - 5 * x, 2.4) -
            13 * groove(x + .55, .18);
      }
      if (y < -26) {
        if (!front) {
          return 15 * groove(x - .32, .35) -
              16 * groove(x + .15, .16) * groove(y + 37, 6);
        }
        return 15 * groove(x, .43) -
            18 * groove(x - .58, .19) -
            11 * groove(y + 28, 3);
      }
      return 10 * groove(x + .22, .3) -
          15 * groove(x - .2, .16) -
          13 * groove(y, 2);
    }
    if (part == _Part.leg) {
      if (y < 12) return -19 * groove(u - .88, .07);
      if (y < 39) {
        if (!front) {
          return 15 * groove(u - .4, .3) -
              17 * groove(x + .1, .18) -
              15 * groove(y - 39, 4);
        }
        final split = .6 - y * .014;
        return 23 * groove(x + .38, .25) * groove(y - 34, 6) +
            14 * groove(x - .59, .29) * groove(y - 27, 9) +
            16 * groove(x + .12, .43) -
            22 * groove(x - split, .16) -
            16 * groove(x + .52, .16) -
            14 * groove(y - 36, 4);
      }
      if (y < 49) {
        return front
            ? 24 * groove(x, .48) * groove(y - 43, 2.3) -
                  24 * groove(y - 48, 2) -
                  12 * groove(u - .65, .15)
            : -20 * groove(y - 43, 3);
      }
      if (!front) {
        return 18 * groove(u - .36, .34) * groove(y - 59 - 3 * x, 9) -
            14 * groove(x, .17) * groove(y - 56, 8);
      }
      return 12 * groove(x - .18, .35) -
          15 * groove(x + .2, .14) -
          12 * groove(y - 86, 3);
    }
    if (y < -73) {
      if (!front) return -15 * groove(y + 74, 4);
      final eyes = groove(u - .39, .21);
      final nose = groove(u, .14);
      return 13 * eyes * groove(y + 84, 1) -
          48 * eyes * groove(y + 82.5, 1.1) +
          24 * nose * groove(y + 80, 2) -
          33 * nose * groove(y + 78, 1) +
          11 * groove(u - .55, .22) * groove(y + 80, 1.7) -
          26 * groove(u, .37) * groove(y + 76, .72) -
          24 * groove(y + 73, 1.3);
    }
    if (y < -61) {
      return -36 * groove(y + 72, 3) -
          21 * groove(u - .36 + (y + 64) * .04, .16) +
          9 * groove(u - .7, .22);
    }
    final center = -32 * groove(u, .065);
    if (!front) {
      if (y > -9) return center + 9 * groove(u - .48, .26);
      return center +
          18 * groove(y + 55 - 11 * u, 4) -
          22 * groove(u - .64, .13) * groove(y + 49, 8) +
          15 * groove(u - .47, .25) -
          22 * groove(y + 50 - 14 * u, 3) -
          13 * groove(y + 23 + 20 * u, 3);
    }
    if (y < -40) {
      return center +
          15 * groove(y + 58 + u * 2, 1.5) -
          18 * groove(y + 56 + u * 2, 1.6) +
          14 * groove(u - .42, .32) -
          20 * groove(u - .86, .12) -
          26 * groove(y + 56, 2) -
          12 * groove(y + 42, 2);
    }
    if (y < -12) {
      final border = .54 - (y + 38) * .006;
      final ridge = groove(u - .24, .22);
      return center -
          28 * groove(y + 40, 1.8) -
          20 * groove(u - border, .085) +
          ridge * (16 - 16 * cos((y + 38) * pi / 3)) -
          12 * groove(y + 18 + 12 * u, 2);
    }
    return -18 * groove(y + 12 * u, 2);
  }

  void _limb(_Part part, double side, {_Layer? foreground}) {
    final profile = _profile(part);
    final cosine = cos(_yaw), sine = sin(_yaw);
    final slices = part == _Part.ear || part == _Part.thumb ? 10 : 32;
    final projected = <List<Offset>>[];
    final angles = <double>[];
    final lights = <List<double>>[];
    for (final (row, ring) in profile.indexed) {
      final previous = profile[max(0, row - 1)];
      final next = profile[min(profile.length - 1, row + 1)];
      final span = next.y - previous.y;
      final slopeX = (next.width - previous.width) / span;
      final slopeZ = (next.depth - previous.depth) / span;
      final centerX = side * (next.x - previous.x) / span;
      final centerZ = (next.z - previous.z) / span;
      final halfWidth = sqrt(
        pow(ring.width * cosine, 2) + pow(ring.depth * sine, 2),
      );
      final center = ring.x * side * cosine + ring.z * sine;
      angles.add(atan2(ring.depth * sine, ring.width * cosine));
      final points = <Offset>[];
      final lighting = <double>[];
      for (var i = 0; i <= slices; i++) {
        final camera = pi * (i / slices - .5);
        final longitude = camera - angles.last;
        points.add(
          Offset(
            center + halfWidth * sin(camera),
            _height(part, ring.y, longitude),
          ),
        );
        // The ellipse normal follows both the taper and the moving center.
        final lateral = sin(longitude);
        final front = cos(longitude);
        final normalX = lateral / ring.width;
        final normalZ = front / ring.depth;
        final up =
            normalX * (centerX + slopeX * lateral) +
            normalZ * (centerZ + slopeZ * front);
        final length = sqrt(normalX * normalX + normalZ * normalZ + up * up);
        final facing = normalZ * cosine - normalX * sine;
        final diffuse = (.88 * facing + .48 * up) / length;
        final rim = pow(sin(camera), 8) * 19;
        lighting.add(
          111 + 97 * diffuse + rim + _relief(part, ring.y, longitude, side),
        );
      }
      projected.add(points);
      lights.add(lighting);
    }
    for (var j = 1; j < profile.length; j++) {
      final top = profile[j - 1], bottom = profile[j];
      final y = (top.y + bottom.y) / 2;
      for (var i = 0; i < slices; i++) {
        final theta =
            pi * ((i + .5) / slices - .5) - (angles[j] + angles[j - 1]) / 2;
        final region = _region(part, y, sin(theta) * side, cos(theta));
        final a = projected[j - 1][i],
            b = projected[j][i],
            c = projected[j - 1][i + 1],
            d = projected[j][i + 1];
        final fabric =
            part == _Part.body && y > -10 || part == _Part.leg && y < 16;
        // Progressively hide the inner edge of the far shoulder and ear.
        // Only these two parts can overlap the torso at shallow angles.
        var layer = _mesh;
        if (foreground != null && y < -34) {
          final outward =
              side * cosine.sign * sin(pi * ((i + .5) / slices - .5));
          final cutoff = sine.abs() * (part == _Part.ear ? 6 : 4) - 1;
          if (outward > cutoff) layer = foreground;
        }
        layer.faces.add(_Strip(a, b, c, d, region, fabric));

        // Blend the overlapping hip and thigh panels into continuous fabric.
        double light(int column, int row) {
          final shade = lights[row][column].clamp(67.0, 241.0);
          if (!fabric) return shade;
          final contrast = ((profile[row].y - 4).abs() / 12).clamp(.15, 1.0);
          return 154 + (shade - 154) * contrast;
        }

        final l1 = light(i, j - 1),
            l2 = light(i, j),
            l3 = light(i + 1, j - 1),
            l4 = light(i + 1, j);
        layer.light.addAll([l1, l2, l3, l3, l2, l4]);
        layer.coordinates.addAll([
          a.dx,
          a.dy,
          b.dx,
          b.dy,
          c.dx,
          c.dy,
          c.dx,
          c.dy,
          b.dx,
          b.dy,
          d.dx,
          d.dy,
        ]);
      }
    }
  }

  late final _positions = Float32List.fromList(_mesh.coordinates);
  void draw(Canvas canvas, double focus) {
    final colors = Int32List(_mesh.light.length);
    for (var i = 0; i < colors.length; i++) {
      final l = _mesh.light[i].round();
      final face = _mesh.faces[i ~/ 6];
      final tone = face.fabric ? l ~/ 5 + 29 : l;
      var rgb =
          (tone << 16) |
          ((tone + 3) << 8) |
          (face.fabric ? tone + 6 : tone + 5);
      if (_selected.contains(face.region)) {
        final orange = Color.fromARGB(
          255,
          min(255, l + 54),
          max(42, l - 79),
          max(21, l - 126),
        );
        rgb = Color.lerp(Color(0xff000000 | rgb), orange, focus)!.toARGB32();
      }
      colors[i] = 0xff000000 | rgb;
    }
    final mesh = Vertices.raw(VertexMode.triangles, _positions, colors: colors);
    canvas.drawVertices(
      mesh,
      BlendMode.modulate,
      Paint()..color = const Color(0xffffffff),
    );
    mesh.dispose();
  }
}

class AnatomyPainter extends CustomPainter {
  final AnatomySurface surface;
  final double zoom, focus;
  const AnatomyPainter(this.surface, this.zoom, {this.focus = 1});
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    final scale = size.height / 210 * zoom;
    canvas.scale(scale);
    canvas.save();
    canvas.translate(0, 98);
    canvas.scale(1, .12);
    canvas.drawCircle(
      Offset.zero,
      44,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x410d1110), Color(0x000d1110)],
        ).createShader(const Rect.fromLTWH(-44, -44, 88, 88)),
    );
    canvas.restore();
    surface.draw(canvas, focus);
    canvas.restore();
  }

  @override
  bool shouldRepaint(AnatomyPainter old) =>
      surface != old.surface || zoom != old.zoom || focus != old.focus;
}
