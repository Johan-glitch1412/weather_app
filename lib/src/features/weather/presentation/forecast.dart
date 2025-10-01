import 'package:flutter/material.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/forecast_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/weather_icon_image.dart';
import 'package:provider/provider.dart';

class Forecast extends StatelessWidget {
  const Forecast({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<WeatherProvider, ForecastData?>(
      selector: (context, provider) => provider.hourlyWeatherProvider,
      builder: (context, forecastData, _) {
        if (forecastData == null) {
          return const SizedBox.shrink();
        }

        // Group entries by day
        final Map<String, ForecastEntry> dailyForecasts = {};
        for (final entry in forecastData.entries) {
          final dateKey = '${entry.dateTime.year}-${entry.dateTime.month}-${entry.dateTime.day}';
          if (!dailyForecasts.containsKey(dateKey)) {
            dailyForecasts[dateKey] = entry;
          }
        }

        final dailyEntries = dailyForecasts.values.take(5).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Text('5-Day Forecast', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            SizedBox(
              height: 150,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: dailyEntries.map((entry) => ForecastItem(entry: entry)).toList(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class ForecastItem extends StatelessWidget {
  const ForecastItem({super.key, required this.entry});

  final ForecastEntry entry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final temp = entry.temp.celsius.toInt().toString();
    final day = _getDayName(entry.dateTime);

    return Container(
      width: 100,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(day, style: textTheme.bodyMedium),
          const SizedBox(height: 5),
          WeatherIconImage(iconUrl: entry.iconUrl, size: 40),
          const SizedBox(height: 5),
          Text('$temp°', style: textTheme.bodyLarge),
        ],
      ),
    );
  }

  String _getDayName(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now).inDays;
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    return ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][dateTime.weekday - 1];
  }
}
