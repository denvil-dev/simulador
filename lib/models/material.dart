import 'package:flutter/material.dart';

enum LabMaterialType {
  copperTube,
  copperPipe,
  aluminumPipe,
  ironBlock,
  plasticBlock,
  copperCoil,
}

class LabMaterial {
  String id;
  Offset position;
  Size size;
  LabMaterialType type;
  double inducedBrightness; // Controla el brillo del bombillo si es un tubo
  double permeability;
  double susceptibility;
  double inducedVoltage;
  double lastFlux;
  double currentPhase;
  LabMaterial({
    required this.id,
    required this.position,
    required this.size,
    required this.type,
    this.inducedBrightness = 0.0,
    this.permeability = 0.0,
    this.susceptibility = 1.0,
    this.inducedVoltage = 0.0,
    this.lastFlux = 0.0,
    this.currentPhase = 0.0,
  });

  bool containsPoint(Offset point) {
    return Rect.fromCenter(
      center: position,
      width: size.width,
      height: size.height,
    ).contains(point);
  }
}
