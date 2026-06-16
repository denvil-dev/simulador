import 'package:flutter/material.dart';

import '../models/charge.dart';
import '../models/magnet.dart';
import '../models/material.dart';

class ObjectFactory {
  static Magnet createMagnet() {
    return Magnet(
      id: DateTime.now().toString(),
      position: const Offset(200, 300),
      strength: 500,
      angle: 0,
    );
  }

  static LabMaterial createIronBlock() {
    return LabMaterial(
      id: DateTime.now().toString(),
      position: const Offset(300, 300),
      size: const Size(80, 80),
      type: LabMaterialType.ironBlock,
      susceptibility: 50,
      permeability: 500,
    );
  }

  static LabMaterial createPlasticBlock() {
    return LabMaterial(
      id: DateTime.now().toString(),
      position: const Offset(300, 300),
      size: const Size(80, 80),
      type: LabMaterialType.plasticBlock,
    );
  }

  static LabMaterial createAluminumBlock() {
    return LabMaterial(
      id: DateTime.now().toString(),
      position: const Offset(300, 300),
      size: const Size(80, 80),
      type: LabMaterialType.aluminumPipe,
      permeability: 1.00002,
      susceptibility: 0.00002,
    );
  }
}