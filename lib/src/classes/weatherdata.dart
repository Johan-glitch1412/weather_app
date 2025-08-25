
import 'package:open_weather_example_flutter/src/classes/temperature.dart';

class WeatherData{

  Temperature temp;
  Temperature minTemp;
  Temperature maxTemp;
  String iconUrl;
  int timestamp;

  WeatherData({
    required this.temp,
    required this.minTemp,
    required this.maxTemp,
    required this.timestamp,
    this.iconUrl = "",
  });

}
