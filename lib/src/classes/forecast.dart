import 'package:open_weather_example_flutter/src/classes/weatherdata.dart';

class ForecastData{

  final List<WeatherData> _hourlyWeatherData = [];

  addWeatherData(WeatherData value) => _hourlyWeatherData.add(value);

  List getForecastList() => _hourlyWeatherData;

  clear() => _hourlyWeatherData.clear();

}
