import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:open_weather_example_flutter/src/api/api.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/api_exception.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/forecast_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_data.dart';

class HttpWeatherRepository {
  HttpWeatherRepository({
    required this.api,
    required this.client,
  });

  final OpenWeatherMapAPI api;
  final http.Client client;

  Future<WeatherData> getWeather({required String city}) async {
    final response = await client.get(api.weather(city));
    if (response.statusCode == 200) {
      return WeatherData.fromJson(json.decode(response.body));
    }else if (response.statusCode == 404) {
      throw CityNotFoundException();
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  Future<ForecastData> getForecast({required String city}) async {
     final response = await client.get(api.forecast(city));
    if (response.statusCode == 200) {
      return ForecastData.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load forecast data');
    }
  }

  void dispose() {
    client.close();
  }
}

