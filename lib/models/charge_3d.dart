class Charge3D {
  String id;

  double x;
  double y;
  double z;

  double value;

  Charge3D({
    required this.id,
    required this.x,
    required this.y,
    required this.z,
    required this.value,
  });

  bool get isPositive => value > 0;
  bool get isNegative => value < 0;
}