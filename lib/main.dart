import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_weather_example_flutter/src/api/api.dart';
import 'package:open_weather_example_flutter/src/api/api_keys.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_repository.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/screens/weather_page.dart';
import 'package:provider/provider.dart';

void main() {
  setupInjection();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final textStyleWithShadow = TextStyle(color: Colors.white, shadows: [
      BoxShadow(
        color: Colors.black12.withOpacity(0.25),
        spreadRadius: 1,
        blurRadius: 4,
        offset: const Offset(0, 0.5),
      )
    ]);
    return MaterialApp(
      title: 'Flutter Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        textTheme: TextTheme(
          displayLarge: textStyleWithShadow,
          displayMedium: textStyleWithShadow,
          displaySmall: textStyleWithShadow,
          headlineMedium: textStyleWithShadow,
          headlineSmall: textStyleWithShadow,
          titleMedium: const TextStyle(color: Colors.white),
          bodyMedium: const TextStyle(color: Colors.white),
          bodyLarge: const TextStyle(color: Colors.white),
          bodySmall: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
      ),
      home: MultiProvider(
          providers: [
            ChangeNotifierProvider<WeatherProvider>(
                // Updated to inject HttpWeatherRepository into WeatherProvider for easier testing and better structure.
                create: (_) => WeatherProvider(
                      HttpWeatherRepository(
                        api: OpenWeatherMapAPI(
                            sl<String>(instanceName: 'api_key')),
                        client: http.Client(),
                      ),
                    ),
                lazy: false),
          ],
          builder: (context, _) {
            // Trigger fetchWeather after the first frame to ensure context is available and avoid calling during build.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final provider =
                  Provider.of<WeatherProvider>(context, listen: false);
              provider.city = 'London';
              provider.fetchWeather();
            });

            return const WeatherPage(city: 'London');
          }),
    );
  }
}
