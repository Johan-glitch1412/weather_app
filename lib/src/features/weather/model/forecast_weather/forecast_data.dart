import 'package:open_weather_example_flutter/src/features/weather/model/current_weather/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/forecast_weather/forecast.dart';

/// Derived model class used in the UI
class ForecastData {
  const ForecastData(this.list);
  factory ForecastData.from(Forecast forecast) {
    return ForecastData(
      forecast.list.map((item) => WeatherData.from(item)).toList(),
    );
  }
  final List<WeatherData> list;
}
