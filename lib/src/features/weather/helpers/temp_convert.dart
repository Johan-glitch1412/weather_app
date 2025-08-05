class TemperatureConverter {
  // The primary constructor stores TemperatureConverter in Celsius
  TemperatureConverter.celsius(this.celsius);

  // Factory constructor to create from Fahrenheit
  factory TemperatureConverter.fahrenheit(double fahrenheit) =>
      TemperatureConverter.celsius((fahrenheit - 32) / (9 / 5));

  final double celsius;

  double get fahrenheit => celsius * (9 / 5) + 32;
}
