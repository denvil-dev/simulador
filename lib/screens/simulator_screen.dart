import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:simuladorcampo/controllers/object_factory.dart';
import 'package:simuladorcampo/controllers/selection_controller.dart';
import 'package:simuladorcampo/controllers/simulation_gesture_controller.dart';
import 'package:simuladorcampo/physics/induction_calculator.dart';

import '../models/charge.dart';
import '../painters/electric_field_painter.dart';
import '../physics/electric_field_calculator.dart';
import 'simulator_3d_screen.dart';
import '../painters/magnet_field_painter.dart';
import '../models/magnet.dart';
import '../models/material.dart';

enum SelectionType { charge, probe }

class SimulatorScreen extends StatefulWidget {
  const SimulatorScreen({super.key});

  @override
  State<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends State<SimulatorScreen>
    with SingleTickerProviderStateMixin {
  final selection = SelectionController();
  final List<Charge> charges = [];
  final List<Magnet> magnets = [];
  List<LabMaterial> labMaterials = []; // ¡AQUÍ LA DEClARAS!
  //rotar

  bool rotatingMagnet = false;
  // selección

  SelectionType? selectedType;

  bool showMagnetic = false;
  // cámara
  Offset _offset = Offset.zero;
  double _scale = 1.0;
  double _baseScale = 1.0;
  bool _panEnabled = true;
  bool probMode = false;
  // sonda
  Offset? probePoint;
  Offset? testChargePos;
  Offset testVelocity = Offset.zero;
  double probeCharge = 1.0;
  double probeMass = 0.001;

  // animación
  late Ticker _ticker;
  int _lastTime = -1;
  double _animationValue = 0.0;

  // UI
  String _preset = 'custom';
  final TextEditingController valueController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      final now = elapsed.inMilliseconds;
      if (_lastTime < 0) {
        _lastTime = now;
        return;
      }
      final dt = (now - _lastTime) / 1000.0;
      _lastTime = now;
      _updateProbe(dt);
      InductionCalculator.update(labMaterials, magnets, dt);
      setState(() => _animationValue = (now % 2000) / 2000.0);
    });
    _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    valueController.dispose();
    super.dispose();
  }

  ///////////////////////SELECCIONAR MATERIALES///////////////////////////////
  void _showMaterialMenu() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Agregar material'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.crop_square),
                title: const Text('Hierro'),
                onTap: () {
                  Navigator.pop(context);

                  setState(() {
                    labMaterials.add(ObjectFactory.createIronBlock());
                  });
                },
              ),

              ListTile(
                leading: const Icon(Icons.crop_square),
                title: const Text('Aluminio'),
                onTap: () {
                  Navigator.pop(context);

                  setState(() {
                    labMaterials.add(
                      LabMaterial(
                        id: DateTime.now().toString(),
                        position: const Offset(300, 300),
                        size: const Size(80, 80),
                        type: LabMaterialType.aluminumPipe,
                        susceptibility: 0.00002,
                        permeability: 1.00002,
                      ),
                    );
                  });
                },
              ),

              ListTile(
                leading: const Icon(Icons.crop_square),
                title: const Text('Bobina de cobre'),
                onTap: () {
                  Navigator.pop(context);

                  setState(() {
                    labMaterials.add(
                      LabMaterial(
                        id: DateTime.now().toString(),
                        position: const Offset(300, 300),
                        size: const Size(100, 100),
                        type: LabMaterialType.copperCoil,
                        inducedVoltage: 2.0,
                        lastFlux: 4.0,
                      ),
                    );
                  });
                },
              ),

              ListTile(
                leading: const Icon(Icons.crop_square),
                title: const Text('Plástico'),
                onTap: () {
                  Navigator.pop(context);

                  setState(() {
                    labMaterials.add(
                      LabMaterial(
                        id: DateTime.now().toString(),
                        position: const Offset(300, 300),
                        size: const Size(80, 80),
                        type: LabMaterialType.plasticBlock,
                      ),
                    );
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  /////ELIMINAR MATERIAL
  ///
  ///
  void deleteMaterialAt(Offset worldPos) {
    for (final material in labMaterials.reversed) {
      if (material.containsPoint(worldPos)) {
        setState(() {
          labMaterials.remove(material);

          if (selection.selectedMaterial == material) {
            selection.selectedMaterial = null;
          }
        });
        return;
      }
    }
  }

  //////seleccionar material
  ///
  ///
  void selectMaterialAt(Offset world) {
    selection.selectedMaterial = null;

    for (final material in labMaterials.reversed) {
      if (material.containsPoint(world)) {
        selection.selectedMaterial = material;

        selection.selectedMagnet = null;
        selection.selectedCharge = null;

        break;
      }
    }
  }

  ////SELECCIONAR IMANES//////////
  void selectMagnetAt(Offset worldPos) {
    for (final m in magnets.reversed) {
      if ((m.position - worldPos).distance <= 30) {
        setState(() {
          selection.selectedMagnet = m;
        });
        return;
      }
    }
    setState(() {
      selection.selectedMagnet = null;
    });
  }

  // ─────────────────────────────────────
  // FÍSICA SONDA
  // ─────────────────────────────────────
  void _updateProbe(double dt) {
    if (testChargePos == null) return;
    if (dt <= 0 || dt > 0.1) return;

    final field = ElectricFieldCalculator.calculateField(
      testChargePos!,
      charges,
    );
    final force = Offset(field.dx * probeCharge, field.dy * probeCharge);
    final accel = Offset(force.dx / probeMass, force.dy / probeMass);

    testVelocity = Offset(
      testVelocity.dx + accel.dx * dt,
      testVelocity.dy + accel.dy * dt,
    );
    testChargePos = Offset(
      testChargePos!.dx + testVelocity.dx * dt,
      testChargePos!.dy + testVelocity.dy * dt,
    );
  }

  // ─────────────────────────────────────
  // SELECCIÓN
  // ─────────────────────────────────────
  void selectAt(Offset worldPos) {
    for (final c in charges.reversed) {
      if (c.containsPoint(worldPos)) {
        setState(() {
          selection.selectedCharge = c;
          selectedType = SelectionType.charge;
        });

        return;
      }
    }
    setState(() {
      selection.selectedCharge = null;
      selectedType = null;
    });
  }

  // ─────────────────────────────────────
  // EDITOR DE CARGA
  // ─────────────────────────────────────
  void _showChargeEditor(Charge charge) {
    final ctrl = TextEditingController(text: charge.value.toStringAsFixed(0));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2E),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: charge.value >= 0
                  ? Colors.redAccent.withOpacity(0.6)
                  : Colors.blueAccent.withOpacity(0.6),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 7,
                    backgroundColor: charge.value >= 0
                        ? Colors.redAccent
                        : Colors.blueAccent,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    charge.value >= 0 ? 'Carga Positiva' : 'Carga Negativa',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),

                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: () {
                      setState(() {
                        charges.remove(charge);
                        if (selection.selectedCharge == charge)
                          selection.selectedCharge = null;
                      });
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Valor de la carga (q)',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ctrl,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                ),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white10,
                  suffixText: 'μC',
                  suffixStyle: const TextStyle(color: Colors.white54),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: charge.value >= 0
                        ? Colors.redAccent
                        : Colors.blueAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final v = double.tryParse(ctrl.text);
                    if (v != null) setState(() => charge.value = v);
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    'Aplicar cambios',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ////EDITOR DE IMANES/////
  ///// ─────────────────────────────────────
  // EDITOR DE IMANES
  // ─────────────────────────────────────
  // ─────────────────────────────────────
  // EDITOR DE IMANES (CON SLIDER Y TEXTFIELD)
  // ─────────────────────────────────────
  void _showMagnetEditor(Magnet magnet) {
    // Convertimos radianes a grados y normalizamos entre 0 y 360
    double currentAngleDeg = (magnet.angle * 180 / pi) % 360;
    if (currentAngleDeg < 0) currentAngleDeg += 360;

    final strengthCtrl = TextEditingController(
      text: magnet.strength.toStringAsFixed(0),
    );
    final angleCtrl = TextEditingController(
      text: currentAngleDeg.toStringAsFixed(0),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        // StatefulBuilder nos permite actualizar el UI solo dentro del modal (para el Slider)
        builder: (BuildContext context, StateSetter setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.purple.withOpacity(0.6),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.explore, color: Colors.purple),
                      const SizedBox(width: 10),
                      const Text(
                        'Editar Imán',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        onPressed: () {
                          setState(() {
                            magnets.remove(magnet);
                            if (selection.selectedMagnet == magnet)
                              selection.selectedMagnet = null;
                          });
                          Navigator.pop(ctx);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Campo para la fuerza
                  _field('Fuerza del imán', strengthCtrl, 'uT', signed: true),
                  const SizedBox(height: 16),

                  // Etiqueta del ángulo
                  const Text(
                    'Ángulo de rotación',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 8),

                  // Fila con el TextField y el Slider
                  Row(
                    children: [
                      // Input de texto directo
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: angleCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: true,
                            decimal: true,
                          ),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white10,
                            suffixText: '°',
                            suffixStyle: const TextStyle(color: Colors.white54),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          onChanged: (value) {
                            final parsedValue = double.tryParse(value);
                            if (parsedValue != null) {
                              setModalState(() {
                                // Clamp para evitar que el Slider crashee si escriben 5000°
                                currentAngleDeg = parsedValue.clamp(0.0, 360.0);
                              });
                              // Actualiza el imán en tiempo real en la pantalla principal
                              setState(() {
                                magnet.angle = parsedValue * pi / 180;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Slider visual
                      Expanded(
                        flex: 3,
                        child: Slider(
                          value: currentAngleDeg,
                          min: 0,
                          max: 360,
                          activeColor: Colors.purpleAccent,
                          inactiveColor: Colors.white24,
                          onChanged: (newValue) {
                            setModalState(() {
                              currentAngleDeg = newValue;
                              angleCtrl.text = newValue.toStringAsFixed(0);
                            });
                            // Actualiza el imán en tiempo real en la pantalla principal
                            setState(() {
                              magnet.angle = newValue * pi / 180;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Botón de aplicar final
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final newStrength = double.tryParse(strengthCtrl.text);
                        final newAngleDeg = double.tryParse(angleCtrl.text);

                        setState(() {
                          if (newStrength != null)
                            magnet.strength = newStrength;
                          if (newAngleDeg != null)
                            magnet.angle = newAngleDeg * pi / 180;
                        });
                        Navigator.pop(ctx);
                      },
                      child: const Text(
                        'Aplicar cambios',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────────────────────
  // EDITOR SONDA
  // ─────────────────────────────────────
  void _showProbeEditor() {
    final chargeCtrl = TextEditingController(text: probeCharge.toString());
    final massCtrl = TextEditingController(text: probeMass.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2E),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.amber.withOpacity(0.5),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(radius: 7, backgroundColor: Colors.amber),
                  const SizedBox(width: 10),
                  const Text(
                    'Partícula de prueba',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.restart_alt, color: Colors.amber),
                    onPressed: () {
                      setState(() {
                        testChargePos = probePoint;
                        testVelocity = Offset.zero;
                      });
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _field('Carga (q)', chargeCtrl, 'μC', signed: true),
              const SizedBox(height: 12),
              _field('Masa (m)', massCtrl, 'kg'),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      probeCharge =
                          double.tryParse(chargeCtrl.text) ?? probeCharge;
                      probeMass = double.tryParse(massCtrl.text) ?? probeMass;
                      testVelocity = Offset.zero;
                    });
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    'Aplicar',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController ctrl,
    String suffix, {
    bool signed = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          keyboardType: TextInputType.numberWithOptions(
            signed: signed,
            decimal: true,
          ),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white10,
            suffixText: suffix,
            suffixStyle: const TextStyle(color: Colors.white54),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────
  // PRESETS
  // ─────────────────────────────────────
  void _applyPreset(String preset) {
    charges.clear();
    switch (preset) {
      case 'dipole':
        charges.addAll([
          Charge(id: 'p', position: const Offset(180, 300), value: 500),
          Charge(id: 'n', position: const Offset(320, 300), value: -500),
        ]);
        break;
      case 'quadrupole':
        charges.addAll([
          Charge(id: 'p1', position: const Offset(180, 220), value: 500),
          Charge(id: 'n1', position: const Offset(320, 220), value: -500),
          Charge(id: 'n2', position: const Offset(180, 380), value: -500),
          Charge(id: 'p2', position: const Offset(320, 380), value: 500),
        ]);
        break;
      case 'pp':
        charges.addAll([
          Charge(id: 'p1', position: const Offset(180, 300), value: 500),
          Charge(id: 'p2', position: const Offset(320, 300), value: 500),
        ]);
        break;
      case 'nn':
        charges.addAll([
          Charge(id: 'n1', position: const Offset(180, 300), value: -500),
          Charge(id: 'n2', position: const Offset(320, 300), value: -500),
        ]);
        break;
    }
  }

  // ─────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    double fieldMagnitude = 0;
    double potential = 0;

    if (probePoint != null) {
      final field = ElectricFieldCalculator.calculateField(
        probePoint!,
        charges,
      );
      fieldMagnitude = sqrt(field.dx * field.dx + field.dy * field.dy);
      potential = ElectricFieldCalculator.calculatePotential(
        probePoint!,
        charges,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Electric Field Lab'),
        actions: [
          // ══════ BOTÓN 2D / 3D ══════
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              icon: const Icon(Icons.view_in_ar, size: 18),
              label: const Text('Ver en 3D', style: TextStyle(fontSize: 13)),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Simulator3DScreen()),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: testChargePos != null
          ? FloatingActionButton(
              heroTag: 'probe2d',
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
              tooltip: 'Editar partícula de prueba',
              onPressed: _showProbeEditor,
              child: const Icon(Icons.tune),
            )
          : null,

      body: Stack(
        children: [
          // ─── SIMULACIÓN 2D ───
          GestureDetector(
            onScaleStart: (_) => _baseScale = _scale,
            onScaleUpdate: (d) {
              setState(() {
                _scale = SimulationGestureController.clampZoom(
                  _baseScale,
                  d.scale,
                );
                if (_panEnabled) {
                  _offset = SimulationGestureController.moveCamera(
                    _offset,
                    d.focalPointDelta,
                  );
                }
                if (selection.selectedMagnet != null) {
                  if (rotatingMagnet) {
                    selection.selectedMagnet!.angle =
                        SimulationGestureController.rotateMagnet(
                          selection.selectedMagnet!.angle,
                          d.focalPointDelta.dx,
                        );
                  } else {
                    selection.selectedMagnet!.position =
                        SimulationGestureController.moveObject(
                          selection.selectedMagnet!.position,
                          d.focalPointDelta,
                          _scale,
                        );
                  }
                }
                if (selection.selectedMaterial != null) {
                  selection.selectedMaterial!.position =
                      SimulationGestureController.moveObject(
                        selection.selectedMaterial!.position,
                        d.focalPointDelta,
                        _scale,
                      );
                }
                selection.selectedCharge?.position +=
                    d.focalPointDelta / _scale;
              });
            },

            onTapDown: (d) {
              final world = SimulationGestureController.screenToWorld(
                d.localPosition,
                _offset,
                _scale,
              );
              selectMaterialAt(world);
              selectMagnetAt(world); // 🧲 primero imanes

              if (probMode) {
                setState(() {
                  probePoint = world;
                  testChargePos = world;
                  testVelocity = Offset.zero;
                });
              } else {
                selectAt(world);
              }
            },

            onLongPressStart: (details) {
              final world = SimulationGestureController.screenToWorld(
                details.localPosition,
                _offset,
                _scale,
              );
              deleteMaterialAt(world);
              if (showMagnetic) {
                // Buscar si tocaste un imán
                for (final m in magnets.reversed) {
                  if ((m.position - world).distance <= 30) {
                    _showMagnetEditor(m);
                    return; // Salimos para no abrir múltiples ventanas
                  }
                }
              } else {
                // Buscar si tocaste una carga
                for (final c in charges.reversed) {
                  if (c.containsPoint(world)) {
                    _showChargeEditor(c);
                    return; // Salimos para no abrir múltiples ventanas
                  }
                }
              }
            },
            child: Transform(
              transform: Matrix4.identity()
                ..translate(_offset.dx, _offset.dy)
                ..scale(_scale),

              child: CustomPaint(
                painter: showMagnetic
                    ? MagnetFieldPainter(
                        magnets,
                        labMaterials,
                        selection.selectedMagnet,
                        selection.selectedMaterial,
                      ) // por ahora vacío o tu lista de imanes
                    : ElectricFieldPainter(
                        charges,
                        selection.selectedCharge,
                        _animationValue,
                      ),
                size: Size.infinite,
              ),
            ),
          ),

          // ─── SONDA ───
          if (testChargePos != null)
            Positioned(
              left: testChargePos!.dx * _scale + _offset.dx - 10,
              top: testChargePos!.dy * _scale + _offset.dy - 10,
              child: GestureDetector(
                onTap: _showProbeEditor,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.yellow,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.amber.withOpacity(0.5),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // ─── PRESETS ───
          Positioned(
            right: 10,
            top: 10,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [BoxShadow(blurRadius: 6)],
              ),
              child: DropdownButton<String>(
                value: _preset,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: 'custom', child: Text('Custom')),
                  DropdownMenuItem(value: 'dipole', child: Text('Dipole')),
                  DropdownMenuItem(value: 'quadrupole', child: Text('Quad')),
                  DropdownMenuItem(value: 'pp', child: Text('++')),
                  DropdownMenuItem(value: 'nn', child: Text('--')),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _preset = v;
                    _applyPreset(v);
                  });
                },
              ),
            ),
          ),

          // ─── PAN TOGGLE ───
          Positioned(
            right: 10,
            top: 70,
            child: FloatingActionButton.small(
              heroTag: 'pan2d',
              backgroundColor: _panEnabled ? Colors.green : Colors.red,
              onPressed: () => setState(() => _panEnabled = !_panEnabled),
              child: Icon(_panEnabled ? Icons.open_with : Icons.lock, size: 18),
            ),
          ),
          Positioned(
            right: 10,
            top: 130,
            child: FloatingActionButton.small(
              heroTag: 'probeMode',
              backgroundColor: probMode ? Colors.amber : Colors.grey,
              onPressed: () {
                setState(() {
                  probMode = !probMode;
                });
              },
              child: const Icon(Icons.my_location),
            ),
          ),
          // ─── BOTONES + / - ───
          // ─── BOTONES DE ACCIÓN (CON CONDICIONAL DE MODO) ───
          Positioned(
            right: 10,
            top: 190,
            child: Column(
              children: [
                // Si NO está en modo magnético, muestra los botones de cargas
                if (!showMagnetic) ...[
                  _addButton(Colors.redAccent, Icons.add, () {
                    setState(
                      () => charges.add(
                        Charge(
                          id: DateTime.now().toString(),
                          position: const Offset(150, 250),
                          value: 500,
                        ),
                      ),
                    );
                  }, 'Carga positiva'),
                  const SizedBox(height: 10),
                  _addButton(Colors.blueAccent, Icons.remove, () {
                    setState(
                      () => charges.add(
                        Charge(
                          id: DateTime.now().toString(),
                          position: const Offset(250, 250),
                          value: -500,
                        ),
                      ),
                    );
                  }, 'Carga negativa'),
                ],

                // Si SÍ está en modo magnético, muestra solo el botón del imán
                if (showMagnetic)
                  _addButton(Colors.purple, Icons.explore, () {
                    setState(() {
                      magnets.add(ObjectFactory.createMagnet());
                    });
                  }, 'Agregar imán'),
                const SizedBox(height: 10),

                _addButton(
                  Colors.blueGrey,
                  Icons.category,
                  _showMaterialMenu,
                  'Materiales',
                ),
              ],
            ),
          ),
          Positioned(
            right: 10,
            top: 400,
            child: FloatingActionButton.small(
              heroTag: 'modeToggle',
              backgroundColor: showMagnetic ? Colors.purple : Colors.orange,
              child: Icon(showMagnetic ? Icons.explore : Icons.bolt, size: 18),
              onPressed: () {
                setState(() {
                  showMagnetic = !showMagnetic;
                });
              },
            ),
          ),

          // ─── HUD ───
          Positioned(
            left: 10,
            bottom: 10,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DefaultTextStyle(
                style: const TextStyle(color: Colors.white, fontSize: 12),
                child: probePoint == null
                    ? const Text('Toca el campo')
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('|E|: ${fieldMagnitude.toStringAsFixed(3)}'),
                          Text('V: ${potential.toStringAsFixed(3)}'),
                          Text('q sonda: $probeCharge μC'),
                          Text('m sonda: $probeMass kg'),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _addMagnetButton(
    Color color,
    IconData icon,
    VoidCallback onTap,
    String tooltip,
  ) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          margin: const EdgeInsets.only(top: 10),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }

  Widget _addButton(
    Color color,
    IconData icon,
    VoidCallback onTap,
    String tooltip,
  ) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}
