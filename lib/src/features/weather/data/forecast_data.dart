import 'package:open_weather_example_flutter/src/features/weather/data/weather_data.dart';

class ForecastData {
  final List<ForecastEntry> entries;

  ForecastData({required this.entries});

  factory ForecastData.fromJson(Map<String, dynamic> json) {
    final list = json['list'] as List;
    return ForecastData(
      entries: list.map((e) => ForecastEntry.fromJson(e)).toList(),
    );
  }
}

class ForecastEntry {
  final DateTime dateTime;
  final Temperature temp;
  final Temperature minTemp;
  final Temperature maxTemp;
  final String description;
  final String iconUrl;

  ForecastEntry({
    required this.dateTime,
    required this.temp,
    required this.minTemp,
    required this.maxTemp,
    required this.description,
    required this.iconUrl,
  });

  factory ForecastEntry.fromJson(Map<String, dynamic> json) {
    final main = json['main'];
    final weather = (json['weather'] as List).first;

    return ForecastEntry(
      dateTime: DateTime.parse(json['dt_txt']),
      temp: Temperature.fromJson(main['temp']),
      minTemp: Temperature.fromJson(main['temp_min']),
      maxTemp: Temperature.fromJson(main['temp_max']),
      description: weather['description'],
      iconUrl: _mapIconToUrl(weather['icon']),
    );
  }

  static String _mapIconToUrl(String iconCode) {
    return 'https://openweathermap.org/img/wn/$iconCode@2x.png';
  }
}

