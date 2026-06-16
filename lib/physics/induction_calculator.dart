import 'package:flutter/material.dart';

import '../models/material.dart';
import '../models/magnet.dart';
import 'magnetic_field_calculator.dart';

class InductionCalculator {
  static void update(
    List<LabMaterial> materials,
    List<Magnet> magnets,
    double dt,
  ) {
    for (final material in materials) {
      if (material.type != LabMaterialType.copperCoil) continue;

      final field = MagneticFieldCalculator.calculateField(
        material.position,
        magnets,
        materials,
      );

      final flux = field.distance;

      material.inducedVoltage = ((flux - material.lastFlux).abs()) / dt;
      material.currentPhase += (material.inducedVoltage / 20) * dt;
      print(
        "Voltaje: ${material.inducedVoltage} "
        "Flujo: $flux "
        "Anterior: ${material.lastFlux}",
      );
      material.lastFlux = flux;
    }
  }
}
