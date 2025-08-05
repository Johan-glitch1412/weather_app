import 'package:flutter/material.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/current_weather/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/widgets/weather_icon_image.dart';
import 'package:provider/provider.dart';

class CurrentWeather extends StatelessWidget {
  const CurrentWeather({super.key});

  @override
  Widget build(BuildContext context) {
    // Expanded the selector to include `status` for loading/error/initial states
    return Selector<WeatherProvider,
            (String city, WeatherStatus status, WeatherData?)>(
        selector: (context, provider) =>
            (provider.city, provider.status, provider.currentWeatherProvider),
        builder: (context, data, _) {
          // Tuple destructuring for readability
          final (city, status, weatherData) = data;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(data.$1, style: Theme.of(context).textTheme.headlineMedium),
              switch (status) {
                WeatherStatus.loading => const CircularProgressIndicator(),
                WeatherStatus.error => const Text("Error loading weather."),
                WeatherStatus.success when weatherData != null =>
                  CurrentWeatherContents(data: weatherData),
                WeatherStatus.initial => const Text("Enter a city to begin."),
                _ => const SizedBox.shrink(),
              }
            ],
          );
        });
  }
}

class CurrentWeatherContents extends StatelessWidget {
  const CurrentWeatherContents({super.key, required this.data});

  final WeatherData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    // Get current unit (metric or imperial)
    final unit = context.watch<WeatherProvider>().unit;

    // Display temperatures in selected unit system
    final temp = unit == 'imperial'
        ? data.temp.fahrenheit.round().toString()
        : data.temp.celsius.round().toString();

    final minTemp = unit == 'imperial'
        ? data.minTemp.fahrenheit.round().toString()
        : data.minTemp.celsius.round().toString();

    final maxTemp = unit == 'imperial'
        ? data.maxTemp.fahrenheit.round().toString()
        : data.maxTemp.celsius.round().toString();

    final highAndLow = 'H:$maxTemp° L:$minTemp°';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WeatherIconImage(iconUrl: data.iconUrl, size: 120),
        Text(temp, style: textTheme.displayMedium),
        Text(highAndLow, style: textTheme.bodyMedium),
      ],
    );
  }
}
