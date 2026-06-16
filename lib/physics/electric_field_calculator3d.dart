import 'dart:math';

import '../models/charge_3d.dart';

class ElectricField3DCalculator {

  static List<double> calculateField(
    double x,
    double y,
    double z,
    List<Charge3D> charges,
  ) {

    double ex = 0;
    double ey = 0;
    double ez = 0;

    for (final charge in charges) {

      final dx = x - charge.x;
      final dy = y - charge.y;
      final dz = z - charge.z;

      final r2 =
          dx * dx +
          dy * dy +
          dz * dz;

      if (r2 < 0.01) continue;

      final inv =
          charge.value /
          (r2 * sqrt(r2));

      ex += dx * inv;
      ey += dy * inv;
      ez += dz * inv;
    }

    return [ex, ey, ez];
  }
}