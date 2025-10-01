import 'package:flutter/cupertino.dart';
import 'package:open_weather_example_flutter/src/api/api.dart';
import 'package:open_weather_example_flutter/src/api/api_keys.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/forecast_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_repository.dart';
import 'package:http/http.dart' as http;

enum WeatherStatus { initial, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  late HttpWeatherRepository repository;

  WeatherProvider({HttpWeatherRepository? repository}) {
    this.repository = repository ?? HttpWeatherRepository(
      api: OpenWeatherMapAPI(sl<String>(instanceName: 'api_key')),
      client: http.Client(),
    );
  }

  String city = 'London';
  WeatherData? currentWeatherProvider;
  ForecastData? hourlyWeatherProvider;
  WeatherStatus weatherStatus = WeatherStatus.initial;
  String? errorMessage;

  Future<void> getWeatherData() async {
      weatherStatus = WeatherStatus.loading;
    notifyListeners();

    try {
      final weather = await repository.getWeather(city: city);
      currentWeatherProvider = weather;
      weatherStatus = WeatherStatus.loaded;

      await getForecastData();
    } catch (e) {
      weatherStatus = WeatherStatus.error;
      errorMessage = e.toString();
    }
    notifyListeners();
  }

  Future<void> getForecastData() async {
    final forecast = await repository.getForecast(city: city);
    hourlyWeatherProvider = forecast;
    notifyListeners();
  }

}
