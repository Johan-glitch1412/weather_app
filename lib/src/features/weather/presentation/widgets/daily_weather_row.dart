import 'package:flutter/material.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/current_weather/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/widgets/daily_weather_item.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/widgets/forecast_weather.dart';

class DailyWeatherRow extends StatelessWidget {
  const DailyWeatherRow({super.key, required this.weatherDataItems});
  final List<WeatherData> weatherDataItems;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      // Maps each day’s data to a widget that visually represents that forecast (DailyWeatherItem).
      children:
          weatherDataItems.map((data) => DailyWeatherItem(data: data)).toList(),
    );
  }
}
