import 'package:flutter/material.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/weather_icon_image.dart';
import 'package:provider/provider.dart';

class CurrentWeather extends StatelessWidget {
  const CurrentWeather({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<WeatherProvider, (String city, WeatherData?, WeatherStatus, String?)>(
      selector: (context, provider) => (
        provider.city,
        provider.currentWeatherProvider,
        provider.weatherStatus,
        provider.errorMessage
      ),
      builder: (context, data, _) {
        final city = data.$1;
        final weatherData = data.$2;
        final status = data.$3;
        final error = data.$4;

        Widget content;
        switch (status) {
          case WeatherStatus.initial:
            content = const Text("No data yet");
            break;
          case WeatherStatus.loading:
            content = const CircularProgressIndicator();
            break;
          case WeatherStatus.loaded:
            if (weatherData != null) {
              content = CurrentWeatherContents(data: weatherData);
            } else {
              content = const Text("No weather data available");
            }
            break;
          case WeatherStatus.error:
            content = Text(error ?? "Something went wrong",
                style: const TextStyle(color: Colors.red));
            break;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(city, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            content,
          ],
        );
      },
    );
  }
}


class CurrentWeatherContents extends StatelessWidget {
  const CurrentWeatherContents({super.key, required this.data});

  final WeatherData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final temp = data.temp.celsius.toInt().toString();
    final minTemp = data.minTemp.celsius.toInt().toString();
    final maxTemp = data.maxTemp.celsius.toInt().toString();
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
