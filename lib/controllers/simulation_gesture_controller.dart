import 'package:flutter/material.dart';

class SimulationGestureController {
  static Offset screenToWorld(
    Offset screenPosition,
    Offset cameraOffset,
    double scale,
  ) {
    return (screenPosition - cameraOffset) / scale;
  }

  static double clampZoom(
    double baseScale,
    double gestureScale,
  ) {
    return (baseScale * gestureScale).clamp(
      0.5,
      4.0,
    );
  }

  static Offset moveObject(
    Offset position,
    Offset delta,
    double scale,
  ) {
    return position + delta / scale;
  }

  static Offset moveCamera(
    Offset cameraOffset,
    Offset delta,
  ) {
    return cameraOffset + delta;
  }

  static double rotateMagnet(
    double currentAngle,
    double dragDeltaX,
  ) {
    return currentAngle + dragDeltaX * 0.01;
  }
}