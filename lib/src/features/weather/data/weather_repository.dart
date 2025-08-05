import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:open_weather_example_flutter/src/api/api.dart';
import 'package:open_weather_example_flutter/src/api/api_keys.dart';
import 'package:open_weather_example_flutter/src/api/api_exception.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/current_weather/weather.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/forecast_weather/forecast.dart';
import 'package:provider/provider.dart';

/// Weather Repository using the http client. Calls API methods and parses responses.
class HttpWeatherRepository {
  // Accepts an API builder and an HTTP client, allowing for easier testing and mocking.
  HttpWeatherRepository({required this.api, required this.client});
  final OpenWeatherMapAPI api;
  final http.Client client;

  // Each method calls the _fetchData helper with a specific API endpoint and JSON parser.
  Future<Forecast> getForecast({
    required String city,
  }) {
    return _fetchData(
      uri: api.forecast(city),
      builder: (data) => Forecast.fromJson(data),
    );
  }

  // Each method calls the _fetchData helper with a specific API endpoint and JSON parser.
  // This call does not provide min and max for the day but instead the min and max currently observed temperature.
  // Rarely returns different values for min and max.
  Future<Weather> getWeather({required String city}) {
    return _fetchData(
      uri: api.weather(city),
      builder: (data) => Weather.fromJson(data),
    );
  }

  // Handles HTTP requests, decodes JSON, and maps the result using the provided builder.
  // Placeholder for datatype.
  Future<T> _fetchData<T>({
    required Uri uri,
    required T Function(dynamic data) builder,
  }) async {
    try {
      final response = await client.get(uri);
      switch (response.statusCode) {
        case 200:
          final data = json.decode(response.body);
          return builder(data);
        case 401:
          throw InvalidApiKeyException();
        case 404:
          throw CityNotFoundException();
        default:
          throw UnknownException();
      }
    } on SocketException catch (_) {
      throw NoInternetConnectionException();
    }
  }
}

// Provider used by rest of the app
final weatherRepositoryProvider = Provider<HttpWeatherRepository>(
  create: (context) => HttpWeatherRepository(
    api: OpenWeatherMapAPI(sl<String>(instanceName: 'api_key')),
    client: http.Client(),
  ),
);
