import 'package:flutter/material.dart';

class Charge {
  String id;
  Offset position;

  /// Valor de la carga en μC
  double value;

  double radius;

  Charge({
    required this.id,
    required this.position,
    required this.value,
    this.radius = 25,
  });

  bool get isPositive => value > 0;

  bool get isNegative => value < 0;

  bool containsPoint(Offset point) {
    return (point - position).distance <= radius;
  }

  Charge copyWith({
    String? id,
    Offset? position,
    double? value,
    double? radius,
  }) {
    return Charge(
      id: id ?? this.id,
      position: position ?? this.position,
      value: value ?? this.value,
      radius: radius ?? this.radius,
    );
  }
}