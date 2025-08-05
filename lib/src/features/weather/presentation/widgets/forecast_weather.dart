import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/current_weather/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/forecast_weather/forecast_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/widgets/daily_weather_row.dart';
import 'package:provider/provider.dart';

// Stateless widget that shows a summarized 5-day weather forecast based on the selected city.
class ForecastWeather extends StatelessWidget {
  const ForecastWeather({super.key});

  @override
  Widget build(BuildContext context) {
    // Watches only the hourlyWeatherProvider from WeatherProvider for rebuilds — avoids unnecessary rebuilds when unrelated data changes.
    return Selector<WeatherProvider, ForecastData?>(
      selector: (_, provider) => provider.hourlyWeatherProvider,
      builder: (context, forecastData, _) {
        if (forecastData == null) {
          return const Center(child: CircularProgressIndicator());
        }

        // Prepares a map to group forecast items by date. Today’s date is set to be skipped later.
        final dailyMap = <String, List<WeatherData>>{};
        final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

        // Groups them by date (excluding today).
        // Each group will later provide a representative weather snapshot.
        for (final item in forecastData.list) {
          final day = DateFormat('yyyy-MM-dd').format(item.date);
          if (day == today) continue; // Skip today
          dailyMap.putIfAbsent(day, () => []).add(item);
        }

        // Selects one entry per day, ideally around midday, to represent that day.
        // Limits forecast to 5 days only.
        final dailyItems = dailyMap.values
            .map((items) => items[items.length ~/ 2]) // midday or closest
            .take(5)
            .toList();

        // Passes these selected daily summaries into a widget that renders the forecast row.
        return DailyWeatherRow(weatherDataItems: dailyItems);
      },
    );
  }
}
