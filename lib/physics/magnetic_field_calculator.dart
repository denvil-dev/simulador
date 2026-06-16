import 'dart:math';
import 'package:flutter/material.dart';
import '../models/magnet.dart';
import '../models/material.dart';

class MagneticFieldCalculator {
  /// Campo total producido por todos los imanes
  static Offset calculateField(
    Offset point,
    List<Magnet> magnets,
    List<LabMaterial> materials,
  ) {
    Offset total = Offset.zero;

    // Campo de los imanes
    for (final magnet in magnets) {
      total += fieldFromMagnet(point, magnet);
    }

    // Efecto de materiales
    // Efecto de materiales
    for (final material in materials) {
      if (material.type != LabMaterialType.ironBlock) continue;

      // 1. Obtenemos el campo externo promedio en el centro del bloque
      Offset externalFieldAtCenter = Offset.zero;
      for (final magnet in magnets) {
        externalFieldAtCenter += fieldFromMagnet(material.position, magnet);
      }

      final magnitude = externalFieldAtCenter.distance;
      if (magnitude < 0.0001)
        continue; // Si el campo es muy débil, no hay inducción

      // 2. Definimos el área física del bloque
      final rect = Rect.fromCenter(
        center: material.position,
        width: material.size.width,
        height: material.size.height,
      );

      // 3. Comportamiento DENTRO del bloque (Flujo B continuo)
      if (rect.contains(point)) {
        // Si el píxel que estamos dibujando está dentro del hierro,
        // forzamos el vector para que fluya recto y amplificado.
        // Esto evita que las líneas reboten.
        total += externalFieldAtCenter * material.permeability;
        continue; // Pasamos al siguiente material sin crear polos aquí
      }

      // 4. Comportamiento FUERA del bloque (Efecto "Embudo")
      // El hierro entero actúa como un gran imán inducido para atraer las líneas.
      final axis = externalFieldAtCenter / magnitude;

      // Colocamos los polos inducidos cerca de los bordes del bloque
      final dipoleRadius =
          (material.size.width < material.size.height
              ? material.size.width
              : material.size.height) *
          0.45;

      final northPole = material.position + axis * dipoleRadius;
      final southPole = material.position - axis * dipoleRadius;

      // Calculamos la fuerza de atracción (ajusta el multiplicador si es necesario)
      final inducedStrength = magnitude * material.permeability * 15.0;
      final clampedStrength = inducedStrength > 3000.0
          ? 3000.0
          : inducedStrength;

      total += _fieldFromPole(point, northPole, clampedStrength);
      total += _fieldFromPole(point, southPole, -clampedStrength);
    }
    return total;
  }

  /// Campo producido por un único imán
  static Offset fieldFromMagnet(Offset point, Magnet magnet) {
    final halfLength = magnet.radius;

    final axis = Offset(cos(magnet.angle), sin(magnet.angle));

    final northPole = magnet.position + axis * halfLength;

    final southPole = magnet.position - axis * halfLength;

    final northField = _fieldFromPole(point, northPole, magnet.strength);

    final southField = _fieldFromPole(point, southPole, -magnet.strength);

    return northField + southField;
  }

  /// Posición del polo norte
  static Offset northPole(Magnet magnet) {
    final axis = Offset(cos(magnet.angle), sin(magnet.angle));

    return magnet.position + axis * magnet.radius;
  }

  /// Posición del polo sur
  static Offset southPole(Magnet magnet) {
    final axis = Offset(cos(magnet.angle), sin(magnet.angle));

    return magnet.position - axis * magnet.radius;
  }

  /// Campo generado por un polo individual
  static Offset _fieldFromPole(Offset point, Offset pole, double strength) {
    final d = point - pole;

    final r2 = d.dx * d.dx + d.dy * d.dy;

    // Evita explosiones numéricas cerca del polo
    if (r2 < 16) {
      return Offset.zero;
    }

    final r = sqrt(r2);

    return Offset(d.dx / r * strength / r2, d.dy / r * strength / r2);
  }
  /// Calcula la corriente eléctrica (flujo de electrones) inducida en un material conductor (Cobre)
  /// basándose en la Ley de Faraday (cambio de campo magnético por movimiento).
  static double calculateInducedCurrentInCopper(
    LabMaterial copper,
    List<Magnet> magnets,
  ) {
    // Si tu enum tiene .copperTube o .copperBlock, asegúrate de mapearlo aquí
    if (copper.type != LabMaterialType.copperTube) return 0.0;

    double totalCurrent = 0.0;

    for (final magnet in magnets) {
      final speed = magnet.velocity.distance;
      if (speed < 0.2) continue; // Si el imán se mueve ridículamente lento, no induce corriente

      // Vector desde el imán hacia el centro del tubo de cobre
      final toMaterial = copper.position - magnet.position;
      final distance = toMaterial.distance;

      if (distance < 10) continue; // Evitar divisiones por cero raras

      // FÍSICA DE LA INDUCCIÓN:
      // 1. Proporcional a la fuerza del imán (strength).
      // 2. Proporcional a la velocidad de movimiento (speed).
      // 3. Inversamente proporcional al cuadrado de la distancia (el efecto cae rápido).
      double rawInduction = (magnet.strength * speed) / (distance * distance);

      // LEY DE LENZ (Direccionalidad):
      // La inducción es máxima si el imán se mueve DIRECTAMENTE hacia el cobre
      // o alejándose de él. Si se mueve de lado (tangencial), el cambio de flujo es menor.
      final movementDirection = magnet.velocity / speed;
      final alignment = (movementDirection.dx * toMaterial.dx + movementDirection.dy * toMaterial.dy) / distance;
      
      // Usamos el valor absoluto porque tanto acercarse (+ flujo) como alejarse (- flujo) genera corriente.
      rawInduction *= alignment.abs();

      totalCurrent += rawInduction;
    }

    // Normalizamos el resultado. Multiplica o divide este factor (ej. * 0.05) 
    // para que se adapte a la escala de velocidad de tu simulación.
    return (totalCurrent * 0.1).clamp(0.0, 100.0);
  }
}
