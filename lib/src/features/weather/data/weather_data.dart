class Temperature {
  final double celsius;

  Temperature(this.celsius);

  factory Temperature.fromJson(dynamic value) {
    return Temperature((value as num).toDouble());
  }
}

class WeatherData {
  final Temperature temp;
  final Temperature minTemp;
  final Temperature maxTemp;
  final String iconUrl;

  WeatherData({
    required this.temp,
    required this.minTemp,
    required this.maxTemp,
    required this.iconUrl,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final main = json['main'];
    final weather = (json['weather'] as List).first;

    return WeatherData(
      temp: Temperature.fromJson(main['temp']),
      minTemp: Temperature.fromJson(main['temp_min']),
      maxTemp: Temperature.fromJson(main['temp_max']),
      iconUrl: _mapIconToUrl(weather['icon']),
    );
  }

  static String _mapIconToUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  }
}
