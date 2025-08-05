import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/current_weather/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/widgets/weather_icon_image.dart';
import 'package:provider/provider.dart';

class DailyWeatherItem extends StatelessWidget {
  const DailyWeatherItem({super.key, required this.data});
  final WeatherData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Dynamically formats temperature based on the selected unit (°C or °F).
    final unit = context.watch<WeatherProvider>().unit;
    final temp = unit == 'imperial'
        ? data.temp.fahrenheit.round().toString()
        : data.temp.celsius.round().toString();

    // Displays the forecast day, weather icon, and temperature in a vertical layout per item.
    return Expanded(
      child: Column(
        children: [
          Text(
            DateFormat.E().format(data.date), // Mon, Tue, etc.
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          WeatherIconImage(iconUrl: data.iconUrl, size: 70),
          const SizedBox(height: 6),
          Text(
            '$temp°',
            style: textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
