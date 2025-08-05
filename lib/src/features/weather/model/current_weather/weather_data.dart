import 'package:open_weather_example_flutter/src/features/weather/helpers/temp_convert.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/current_weather/weather.dart';

class WeatherData {
  WeatherData({
    required this.temp,
    required this.minTemp,
    required this.maxTemp,
    required this.icon,
    required this.date,
  });

  factory WeatherData.from(Weather weather) {
    return WeatherData(
      temp: TemperatureConverter.celsius(weather.weatherParams.temp),
      minTemp: TemperatureConverter.celsius(weather.weatherParams.tempMin),
      maxTemp: TemperatureConverter.celsius(weather.weatherParams.tempMax),
      icon: weather.weatherInfo[0].icon,
      date: DateTime.fromMillisecondsSinceEpoch(weather.dt * 1000),
    );
  }

  final TemperatureConverter temp;
  final TemperatureConverter minTemp;
  final TemperatureConverter maxTemp;
  final String icon;
  final DateTime date;

  String get iconUrl {
    // https://openweathermap.org/weather-conditions
    return "https://openweathermap.org/img/wn/$icon@2x.png";
  }
}
