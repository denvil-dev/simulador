import 'dart:math';

import 'package:flutter/material.dart';

import '../models/charge.dart';
import '../physics/electric_field_calculator.dart';

class ElectricFieldPainter extends CustomPainter {
  final List<Charge> charges;
  final Charge? selectedCharge;
  final double animationValue;
  
  ElectricFieldPainter(this.charges, this.selectedCharge, this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    
    if (charges.isNotEmpty) {
      _drawPotentialMap(canvas, size);
    }
    _drawGrid(canvas, size);

    if (charges.isNotEmpty) {
      _drawEquipotentialLines(canvas, size);
    }

    if (charges.isNotEmpty) {
      _drawElectricField(canvas, size);
    }

    _drawFieldLines(canvas, size);

    _drawCharges(canvas);
  }

  void _drawEquipotentialLines(Canvas canvas, Size size) {
    const cellSize = 10.0;

    final paint = Paint()
      ..color = Colors.white.withOpacity(0.65)
      ..strokeWidth = 5;

    const levels = [-5.0, -2.5, -1.0, -0.5, 0.5, 1.0, 2.5, 5.0];

    for (final level in levels) {
      for (double x = 0; x < size.width; x += cellSize) {
        for (double y = 0; y < size.height; y += cellSize) {
          final p1 = Offset(x, y);
          final p2 = Offset(x + cellSize, y);
          final p3 = Offset(x, y + cellSize);

          final v1 = ElectricFieldCalculator.calculatePotential(p1, charges);

          final v2 = ElectricFieldCalculator.calculatePotential(p2, charges);

          final v3 = ElectricFieldCalculator.calculatePotential(p3, charges);

          if ((v1 - level) * (v2 - level) < 0) {
            canvas.drawLine(p1, p2, paint);
          }

          if ((v1 - level) * (v3 - level) < 0) {
            canvas.drawLine(p1, p3, paint);
          }
        }
      }
    }
  }

  void _drawFieldLines(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final charge in charges) {
      if (!charge.isPositive) {
        paint.color = Colors.blue;
      } else {
        paint.color = Colors.red;
      }

      for (double angle = 0; angle < 360; angle += 20) {
        final radians = angle * pi / 180;

        Offset current = Offset(
          charge.position.dx + cos(radians) * (charge.radius + 5),
          charge.position.dy + sin(radians) * (charge.radius + 5),
        );

        final path = Path();

        path.moveTo(current.dx, current.dy);

        for (int i = 0; i < 300; i++) {
          final field = ElectricFieldCalculator.calculateField(
            current,
            charges,
          );

          final magnitude = sqrt(field.dx * field.dx + field.dy * field.dy);

          if (magnitude < 0.00001) {
            break;
          }

          const step = 5.0;

          final direction = Offset(field.dx / magnitude, field.dy / magnitude);

          current += Offset(direction.dx * step, direction.dy * step);

          path.lineTo(current.dx, current.dy);
          if (i % 15 == 0) {
            final phase = ((i / 15) + animationValue * 20) % 20;

            if (phase < 1) {
              canvas.drawCircle(
                current,
                4,
                Paint()
                  ..color = const Color.fromARGB(255, 3, 255, 255)
                  ..style = PaintingStyle.fill,
              );
            }
          }
          if (current.dx < 0 ||
              current.dx > size.width ||
              current.dy < 0 ||
              current.dy > size.height) {
            break;
          }

          bool reachedNegative = false;

          for (final other in charges) {
            if (!other.isNegative) {
              continue;
            }

            final distance = (current - other.position).distance;

            if (distance < other.radius) {
              reachedNegative = true;
              break;
            }
          }

          if (reachedNegative) {
            break;
          }
        }

        canvas.drawPath(path, paint);
      }
    }
  }

  void _drawPotentialMap(Canvas canvas, Size size) {
    const cellSize = 20.0;

    for (double x = 0; x < size.width; x += cellSize) {
      for (double y = 0; y < size.height; y += cellSize) {
        final point = Offset(x, y);

        final potential = ElectricFieldCalculator.calculatePotential(
          point,
          charges,
        );

        Color color;

        final normalized = (potential / 2.0).clamp(-1.0, 1.0);

        if (normalized > 0) {
          color = Color.lerp(Colors.green, Colors.red, normalized)!;
        } else {
          color = Color.lerp(Colors.green, Colors.blue, -normalized)!;
        }

        canvas.drawRect(
          Rect.fromLTWH(x, y, cellSize, cellSize),
          Paint()..color = color.withOpacity(0.35),
        );
      }
    }
  }

  void _drawGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.12)
      ..strokeWidth = 1;

    const spacing = 40.0;

    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawElectricField(Canvas canvas, Size size) {
    const spacing = 40.0;

    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        final point = Offset(x, y);

        final field = ElectricFieldCalculator.calculateField(point, charges);

        final magnitude = sqrt(field.dx * field.dx + field.dy * field.dy);

        if (magnitude < 0.0001) continue;

        final angle = atan2(field.dy, field.dx);

        Color color;

        if (magnitude < 0.01) {
          color = Colors.blue;
        } else if (magnitude < 0.05) {
          color = Colors.green;
        } else {
          color = Colors.red;
        }

        final flowOffset = Offset(
          cos(angle) * animationValue * 20,
          sin(angle) * animationValue * 20,
        );

        _drawArrow(canvas, point + flowOffset, angle, color);
      }
    }
  }

  void _drawArrow(Canvas canvas, Offset center, double angle, Color color) {
    const length = 14.0;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;

    final end = Offset(
      center.dx + cos(angle) * length,
      center.dy + sin(angle) * length,
    );

    canvas.drawLine(center, end, paint);

    const arrowSize = 5.0;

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

  void _drawCharges(Canvas canvas) {
    for (final charge in charges) {
      if (charge == selectedCharge) {
        canvas.drawCircle(
          charge.position,
          charge.radius + 6,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..color = Colors.amber,
        );
      }

      final circlePaint = Paint()
        ..color = charge.isPositive ? Colors.red : Colors.blue;

      canvas.drawCircle(charge.position, charge.radius, circlePaint);

      final symbolPainter = TextPainter(
        text: TextSpan(
          text: charge.isPositive ? '+' : '-',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      symbolPainter.layout();

      symbolPainter.paint(
        canvas,
        Offset(
          charge.position.dx - symbolPainter.width / 2,
          charge.position.dy - symbolPainter.height / 2,
        ),
      );

      final valuePainter = TextPainter(
        text: TextSpan(
          text: '${charge.value.toStringAsFixed(1)} μC',
          style: const TextStyle(
            color: Colors.black87,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      );

      valuePainter.layout();

      valuePainter.paint(
        canvas,
        Offset(
          charge.position.dx - valuePainter.width / 2,
          charge.position.dy + charge.radius + 8,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ElectricFieldPainter oldDelegate) {
    return true;
  }



}
