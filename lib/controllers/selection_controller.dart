import '../models/charge.dart';
import '../models/magnet.dart';
import '../models/material.dart';

class SelectionController {
  Charge? selectedCharge;
  Magnet? selectedMagnet;
  LabMaterial? selectedMaterial;

  void clear() {
    selectedCharge = null;
    selectedMagnet = null;
    selectedMaterial = null;
  }
}
