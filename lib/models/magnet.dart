import 'package:flutter/material.dart';

class Magnet {
  String id;
  Offset position;
  double strength;
  double angle;
  double radius;

  /// VELOCIDAD ACTUAL DEL IMÁN (píxeles por frame o por segundo)
  /// Crucial para calcular la inducción electromagnética en el cobre.
  Offset velocity;

  Magnet({
    required this.id,
    required this.position,
    required this.strength,
    required this.angle,
    this.radius = 25,
    this.velocity = Offset.zero, // Por defecto está quieto
  });

  bool containsPoint(Offset point) {
    return (point - position).distance <= radius;
  }

  Magnet copyWith({
    String? id,
    Offset? position,
    double? strength,
    double? angle,
    double? radius,
    Offset? velocity, // Añadido aquí
  }) {
    return Magnet(
      id: id ?? this.id,
      position: position ?? this.position,
      strength: strength ?? this.strength,
      angle: angle ?? this.angle,
      radius: radius ?? this.radius,
      velocity: velocity ?? this.velocity, // Añadido aquí
    );
  }
}
