import 'package:flutter/cupertino.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_repository.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/current_weather/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/forecast_weather/forecast_data.dart';

// Track loading state and error handling more clearly in the UI.
enum WeatherStatus { initial, loading, success, error }

class WeatherProvider extends ChangeNotifier {
  late final HttpWeatherRepository repository;
  // Moved HttpWeatherRepository initialization out of the class to allow injection via constructor. This improves testability and supports mocking in unit tests.
  WeatherProvider(this.repository);

  String _city = 'London';
  String _unit = 'metric';

  WeatherData? currentWeatherProvider;
  ForecastData? hourlyWeatherProvider;

  // Track loading state and error handling more clearly in the UI.
  WeatherStatus status = WeatherStatus.initial;
  String? errorMessage;

  // Replaced public city and added unit fields with private variables and getters/setters to better control updates and side effects.
  String get unit {
    return _unit;
  }

  String get city {
    return _city;
  }

  set unit(String newUnit) {
    if (_unit != newUnit) {
      _unit = newUnit;
      // re-render widgets with new display units
      notifyListeners();
    }
  }

  set city(String newCity) {
    if (_city != newCity) {
      _city = newCity;
      // re-render widgets with new display units
      fetchWeather();
    }
  }

  // Centralized the logic for retrieving both current weather and forecast data in a single, coordinated call.
  Future<void> fetchWeather() async {
    status = WeatherStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      await getWeatherData();
      await getForecastData();
      status = WeatherStatus.success;
    } catch (e) {
      status = WeatherStatus.error;
      errorMessage = 'Failed to load weather data. Please try again.';
    }
    notifyListeners();
  }

  Future<void> getWeatherData() async {
    final weather = await repository.getWeather(city: _city);
    currentWeatherProvider = WeatherData.from(weather);
  }

  Future<void> getForecastData() async {
    final forecast = await repository.getForecast(city: _city);
    hourlyWeatherProvider = ForecastData.from(forecast);
  }
}
