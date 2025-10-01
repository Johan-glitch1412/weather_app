class Temperature {
  final double celsius;
  Temperature(this.celsius);

  factory Temperature.fromJson(dynamic value) {
    return Temperature((value as num).toDouble());
  }
}