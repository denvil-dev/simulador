import 'dart:math';
import 'package:flutter/material.dart';

import '../models/charge.dart';

class ElectricFieldCalculator {
  /// Campo eléctrico total en un punto
  static Offset calculateField(
    Offset point,
    List<Charge> charges,
  ) {
    double ex = 0;
    double ey = 0;

    for (final charge in charges) {
      final dx = point.dx - charge.position.dx;
      final dy = point.dy - charge.position.dy;

      final r2 = dx * dx + dy * dy;

      // Evita explosiones numéricas cerca del centro
      if (r2 < 100) continue;

      final r = sqrt(r2);

      final fieldMagnitude =
          charge.value / r2;

      ex += fieldMagnitude * dx / r;
      ey += fieldMagnitude * dy / r;
    }

    return Offset(ex, ey);
  }

  /// Magnitud del campo eléctrico
  static double calculateFieldMagnitude(
    Offset point,
    List<Charge> charges,
  ) {
    final field =
        calculateField(point, charges);

    return sqrt(
      field.dx * field.dx +
          field.dy * field.dy,
    );
  }

  /// Potencial eléctrico
  static double calculatePotential(
    Offset point,
    List<Charge> charges,
  ) {
    double potential = 0;

    for (final charge in charges) {
      final dx =
          point.dx - charge.position.dx;

      final dy =
          point.dy - charge.position.dy;

      final r =
          sqrt(dx * dx + dy * dy);

      if (r < 10) continue;

      potential += charge.value / r;
    }

    return potential;
  }

  /// Dirección del campo en radianes
  static double calculateAngle(
    Offset point,
    List<Charge> charges,
  ) {
    final field =
        calculateField(point, charges);

    return atan2(
      field.dy,
      field.dx,
    );
  }
}