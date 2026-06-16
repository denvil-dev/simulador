import 'dart:math';
import 'package:flutter/material.dart';

import '../models/magnet.dart';
import '../physics/magnetic_field_calculator.dart';
import '../models/material.dart';

class MagnetFieldPainter extends CustomPainter {
  final List<Magnet> magnets;
  final Magnet? selectedMagnet;
  final List<Offset> particles = [];
  final List<LabMaterial> materials;
  final LabMaterial? selectedMaterial;
  MagnetFieldPainter(
    this.magnets,
    this.materials,
    this.selectedMagnet,
    this.selectedMaterial,
  );

  @override
  void paint(Canvas canvas, Size size) {
    _drawMagneticField(canvas, size);
    _drawFieldLines(canvas, size, magnets, materials);
    if (magnets.isEmpty) return;

    _drawMagnets(canvas, size, selectedMagnet);
    _drawMaterials(canvas);
  }

  void _drawMagneticField(Canvas canvas, Size size) {
    const spacing = 50.0;

    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        final point = Offset(x, y);

        // ==========================
        // NO dibujar sobre materiales
        // ==========================
        bool insideMaterial = false;

        for (final material in materials) {
          final rect = Rect.fromCenter(
            center: material.position,
            width: material.size.width,
            height: material.size.height,
          );

          if (rect.contains(point)) {
            insideMaterial = true;
            break;
          }
        }

        if (insideMaterial) continue;

        // ==========================
        // Campo magnético
        // ==========================
        final totalField = MagneticFieldCalculator.calculateField(
          point,
          magnets,
          materials,
        );

        final magnitude = totalField.distance;

        if (magnitude < 0.0001) continue;

        final angle = atan2(totalField.dy, totalField.dx);

        Color color;

        if (magnitude < 0.01) {
          color = Colors.blue;
        } else if (magnitude < 0.05) {
          color = Colors.green;
        } else {
          color = Colors.red;
        }

        _drawArrow(canvas, point, angle, color);
      }
    }
  }

  void _drawArrow(Canvas canvas, Offset center, double angle, Color color) {
    const length = 14.0;
    const arrowSize = 5.0;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final end = Offset(
      center.dx + cos(angle) * length,
      center.dy + sin(angle) * length,
    );

    canvas.drawLine(center, end, paint);

    final left = Offset(
      end.dx - cos(angle - pi / 6) * arrowSize,
      end.dy - sin(angle - pi / 6) * arrowSize,
    );

    final right = Offset(
      end.dx - cos(angle + pi / 6) * arrowSize,
      end.dy - sin(angle + pi / 6) * arrowSize,
    );

    canvas.drawLine(end, left, paint);
    canvas.drawLine(end, right, paint);
  }

  @override
  bool shouldRepaint(covariant MagnetFieldPainter oldDelegate) {
    return true;
  }

  void _drawMagnets(Canvas canvas, Size size, Magnet? selectedMagnet) {
    for (final magnet in magnets) {
      const width = 60.0;
      const height = 20.0;

      canvas.save();

      // 🧭 mover al centro del imán
      canvas.translate(magnet.position.dx, magnet.position.dy);

      // 🔄 rotar
      canvas.rotate(magnet.angle);

      final isSelected = magnet == selectedMagnet;

      // ✨ HIGHLIGHT (IMPORTANTE: dentro del transform)
      if (isSelected) {
        final highlightPaint = Paint()
          ..color = const Color.fromARGB(255, 0, 0, 0).withOpacity(0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 90, height: 40),
            const Radius.circular(8),
          ),
          highlightPaint,
        );
      }

      // 🟥 Norte
      final rectLeft = Rect.fromCenter(
        center: Offset(-width / 4, 0),
        width: width / 2,
        height: height,
      );

      // 🟦 Sur
      final rectRight = Rect.fromCenter(
        center: Offset(width / 4, 0),
        width: width / 2,
        height: height,
      );

      final paintNorth = Paint()..color = const Color.fromARGB(255, 0, 64, 255);
      final paintSouth = Paint()..color = const Color.fromARGB(255, 255, 2, 2);

      canvas.drawRRect(
        RRect.fromRectAndRadius(rectLeft, const Radius.circular(4)),
        paintNorth,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rectRight, const Radius.circular(4)),
        paintSouth,
      );

      // 🔤 texto central
      final textPainter = TextPainter(
        text: const TextSpan(
          text: " S  N",
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      textPainter.layout();

      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      final axisPaint = Paint()
        ..color = const Color.fromARGB(255, 0, 0, 0).withOpacity(0.8)
        ..strokeWidth = 2;

      final start = const Offset(-30, 0);
      final end = const Offset(30, 0);

      canvas.drawLine(start, end, axisPaint);

      // flechita al final (N → S)
      final arrowSize = 4.0;

      canvas.drawLine(end, end + Offset(-6, -arrowSize), axisPaint);

      canvas.drawLine(end, end + Offset(-6, arrowSize), axisPaint);
      canvas.restore();
    }
  }

  void _drawFieldLines(
    Canvas canvas,
    Size size,
    List<Magnet> magnets,
    List<LabMaterial> materials,
  ) {
    final paint = Paint()
      ..color = const Color.fromARGB(255, 50, 50, 50)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const step = 4.0;
    const maxSteps = 600;

    for (final magnet in magnets) {
      final axis = Offset(cos(magnet.angle), sin(magnet.angle));

      final northPole = magnet.position + axis * magnet.radius;
      final southPole = magnet.position - axis * magnet.radius;

      // ========================================================
      // 🌱 1. Sembrado desde el Norte (Avanza con el campo)
      // ========================================================
      for (double angle = 0; angle < 360; angle += 15) {
        final radians = angle * pi / 180;

        Offset current = Offset(
          northPole.dx + cos(radians) * 6,
          northPole.dy + sin(radians) * 6,
        );

        final path = Path()..moveTo(current.dx, current.dy);

        for (int i = 0; i < maxSteps; i++) {
          final field = MagneticFieldCalculator.calculateField(
            current,
            magnets,
            materials,
          );

          final magnitude = field.distance;
          if (magnitude < 0.0001) break;

          final direction = Offset(field.dx / magnitude, field.dy / magnitude);

          // Avanza en la dirección del campo (+)
          current += direction * step;

          final visible =
              current.dx >= 0 &&
              current.dx <= size.width &&
              current.dy >= 0 &&
              current.dy <= size.height;

          if (visible) {
            path.lineTo(current.dx, current.dy);
          }

          if (i % 15 == 0 && visible) {
            canvas.drawCircle(
              current,
              2,
              Paint()
                ..color = Colors.cyan
                ..style = PaintingStyle.fill,
            );
          }

          bool reachedSouthPole = false;
          for (final otherMagnet in magnets) {
            final otherAxis = Offset(
              cos(otherMagnet.angle),
              sin(otherMagnet.angle),
            );
            final otherSouth =
                otherMagnet.position - otherAxis * otherMagnet.radius;

            if ((current - otherSouth).distance < 8) {
              reachedSouthPole = true;
              break;
            }
          }

          if (reachedSouthPole) break;
        }

        canvas.drawPath(path, paint);
      }

      // ========================================================
      // 🌱 2. Sembrado desde el Sur (Va en CONTRA del campo)
      // ========================================================
      for (double angle = 0; angle < 360; angle += 15) {
        final radians = angle * pi / 180;

        Offset current = Offset(
          southPole.dx + cos(radians) * 6,
          southPole.dy + sin(radians) * 6,
        );

        final path = Path()..moveTo(current.dx, current.dy);

        for (int i = 0; i < maxSteps; i++) {
          final field = MagneticFieldCalculator.calculateField(
            current,
            magnets,
            materials,
          );

          final magnitude = field.distance;
          if (magnitude < 0.0001) break;

          final direction = Offset(field.dx / magnitude, field.dy / magnitude);

          // 🔥 LA CLAVE: Restamos (-) para rastrear de dónde venía la línea
          current -= direction * step;

          final visible =
              current.dx >= 0 &&
              current.dx <= size.width &&
              current.dy >= 0 &&
              current.dy <= size.height;

          if (visible) {
            path.lineTo(current.dx, current.dy);
          }

          if (i % 15 == 0 && visible) {
            canvas.drawCircle(
              current,
              2,
              Paint()
                ..color = Colors.cyan
                ..style = PaintingStyle.fill,
            );
          }

          // 🧲 Como vamos en reversa, ahora buscamos si chocamos con un polo Norte
          bool reachedNorthPole = false;
          for (final otherMagnet in magnets) {
            final otherAxis = Offset(
              cos(otherMagnet.angle),
              sin(otherMagnet.angle),
            );
            final otherNorth =
                otherMagnet.position + otherAxis * otherMagnet.radius;

            if ((current - otherNorth).distance < 8) {
              reachedNorthPole = true;
              break;
            }
          }

          if (reachedNorthPole) break;
        }

        canvas.drawPath(path, paint);
      }
    }
  }

  void _drawMaterials(Canvas canvas) {
    for (final material in materials) {
      final isSelected = material == selectedMaterial;

      Paint paint;

      switch (material.type) {
        case LabMaterialType.copperPipe:
          paint = Paint()..color = Colors.orange;
          break;

        case LabMaterialType.aluminumPipe:
          paint = Paint()
            ..shader = LinearGradient(
              colors: [
                const Color(0xFFE6E6E6), // luz
                const Color(0xFFB5B5B5), // medio
                const Color(0xFF8C8C8C), // sombra
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(Rect.fromLTWH(0, 0, 100, 100));
          break;
        case LabMaterialType.ironBlock:
          paint = Paint()
            ..shader = LinearGradient(
              colors: [
                const Color(0xFF5A6A78), // brillo frío
                const Color(0xFF3E4A55), // medio
                const Color(0xFF1F262C), // sombra profunda
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(Rect.fromLTWH(0, 0, 100, 100));
          break;

        case LabMaterialType.plasticBlock:
          paint = Paint()..color = Colors.green;
          break;

        case LabMaterialType.copperTube:
          paint = Paint()..color = Colors.deepOrange;
          break;

        case LabMaterialType.copperCoil:
          paint = Paint()..color = Colors.orange;
          break;
      }

      final rect = Rect.fromCenter(
        center: material.position,
        width: material.size.width,
        height: material.size.height,
      );

      // Cuerpo del material
      if (material.type != LabMaterialType.copperCoil) {
        canvas.drawRect(rect, paint);
      }
      // Bobina
      if (material.type == LabMaterialType.copperCoil) {
        const turns = 8;

        for (int i = 0; i < turns; i++) {
          final x = rect.left + rect.width * ((i + 0.5) / turns);

          final coilRect = Rect.fromCenter(
            center: Offset(x, rect.center.dy),
            width: 14,
            height: rect.height * 0.85,
          );

          final gradient = LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              const Color(0xFF5A2D0C),
              const Color(0xFFB87333),
              const Color(0xFFFFD59A),
              const Color(0xFFB87333),
              const Color(0xFF5A2D0C),
            ],
          );

          final shaderPaint = Paint()
            ..shader = gradient.createShader(coilRect)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5;

          canvas.drawOval(coilRect, shaderPaint);
          if (material.inducedVoltage > 0.5) {
            for (int e = 0; e < 3; e++) {
              final t = (material.currentPhase + i * 0.15 + e * 0.33) % 1.0;

              final electron = Offset(
                coilRect.center.dx + cos(t * 2 * pi) * coilRect.width / 2,
                coilRect.center.dy + sin(t * 2 * pi) * coilRect.height / 2,
              );

              // electrón
              canvas.drawCircle(
                electron,
                7,
                Paint()..color = const Color.fromARGB(255, 0, 200, 255),
              );

              // signo negativo
              final textPainter = TextPainter(
                text: const TextSpan(
                  text: "-",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                textDirection: TextDirection.ltr,
              );

              textPainter.layout();

              textPainter.paint(
                canvas,
                Offset(
                  electron.dx - textPainter.width / 2,
                  electron.dy - textPainter.height / 2,
                ),
              );
            }
          }
        }

        final brightness = (material.inducedVoltage / 100.0).clamp(0.0, 1.0);

        final wirePaint = Paint()
          ..color = Colors.black
          ..strokeWidth = 3;

        final bulbCenter = Offset(
          material.position.dx,
          material.position.dy - 55,
        );

        // extremos de la bobina
        final leftCoil = Offset(rect.left + 8, rect.center.dy);

        final rightCoil = Offset(rect.right - 8, rect.center.dy);

        // cables
        canvas.drawLine(
          leftCoil,
          Offset(leftCoil.dx, bulbCenter.dy),
          wirePaint,
        );

        canvas.drawLine(
          Offset(leftCoil.dx, bulbCenter.dy),
          Offset(bulbCenter.dx - 15, bulbCenter.dy),
          wirePaint,
        );

        canvas.drawLine(
          rightCoil,
          Offset(rightCoil.dx, bulbCenter.dy),
          wirePaint,
        );

        canvas.drawLine(
          Offset(rightCoil.dx, bulbCenter.dy),
          Offset(bulbCenter.dx + 15, bulbCenter.dy),
          wirePaint,
        );
        final bulbPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

        canvas.drawCircle(bulbCenter, 12, bulbPaint);
        if (brightness > 0.02) {
          canvas.drawCircle(
            bulbCenter,
            22,
            Paint()
              ..color = Colors.yellow.withOpacity(brightness * 0.5)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
          );

          canvas.drawCircle(
            bulbCenter,
            10,
            Paint()..color = Colors.yellow.withOpacity(brightness),
          );
        }
        canvas.drawLine(
          bulbCenter + const Offset(-4, 2),
          bulbCenter + const Offset(4, 2),
          Paint()
            ..color = Colors.orange
            ..strokeWidth = 2,
        );

        canvas.drawLine(
          bulbCenter + const Offset(-4, 2),
          bulbCenter + const Offset(-2, -2),
          Paint()
            ..color = Colors.orange
            ..strokeWidth = 2,
        );

        canvas.drawLine(
          bulbCenter + const Offset(4, 2),
          bulbCenter + const Offset(2, -2),
          Paint()
            ..color = Colors.orange
            ..strokeWidth = 2,
        );

        final textPainter = TextPainter(
          text: TextSpan(
            text: "${material.inducedVoltage.toStringAsFixed(1)} V",
            style: const TextStyle(
              color: Color.fromARGB(255, 0, 0, 0),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        );

        textPainter.layout();

        textPainter.paint(
          canvas,
          Offset(
            material.position.dx - textPainter.width / 2,
            material.position.dy + 45,
          ),
        );
      }
      // Selección
      if (isSelected) {
        canvas.drawRect(
          rect.inflate(4),
          Paint()
            ..color = Colors.amber
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
    }
  }
}
