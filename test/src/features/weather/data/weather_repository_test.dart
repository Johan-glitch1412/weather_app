import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:open_weather_example_flutter/src/api/api.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/api_exception.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/forecast_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_data.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_repository.dart';

class MockHttpClient extends Mock implements http.Client {}

const encodedWeatherJsonResponse = """
{
  "coord": {
    "lon": -122.08,
    "lat": 37.39
  },
  "weather": [
    {
      "id": 800,
      "main": "Clear",
      "description": "clear sky",
      "icon": "01d"
    }
  ],
  "base": "stations",
  "main": {
    "temp": 282.55,
    "feels_like": 281.86,
    "temp_min": 280.37,
    "temp_max": 284.26,
    "pressure": 1023,
    "humidity": 100
  },
  "visibility": 16093,
  "wind": {
    "speed": 1.5,
    "deg": 350
  },
  "clouds": {
    "all": 1
  },
  "dt": 1560350645,
  "sys": {
    "type": 1,
    "id": 5122,
    "message": 0.0139,
    "country": "US",
    "sunrise": 1560343627,
    "sunset": 1560396563
  },
  "timezone": -25200,
  "id": 420006353,
  "name": "Mountain View",
  "cod": 200
  }  
""";

final expectedWeatherFromJson =
    WeatherData.fromJson(json.decode(encodedWeatherJsonResponse));
    
class MockHttpWeatherRepository extends Mock implements HttpWeatherRepository {}
void main() {
  group('WeatherProvider', () {
    late MockHttpClient mockHttpClient;
    late OpenWeatherMapAPI api;
    late HttpWeatherRepository weatherRepository;
    late WeatherProvider weatherProvider;
    late HttpWeatherRepository mockRepository;

    setUp(() {
      mockHttpClient = MockHttpClient();
      api = OpenWeatherMapAPI('apiKey');
      weatherRepository =
          HttpWeatherRepository(api: api, client: mockHttpClient);
      mockRepository = MockHttpWeatherRepository();
      weatherProvider = WeatherProvider(repository: mockRepository);
    });

    test('repository with mocked http client, success', () async {
      when(() => mockHttpClient.get(api.weather('Mountain View'))).thenAnswer(
          (_) async => http.Response(encodedWeatherJsonResponse, 200));

      final result = await weatherRepository.getWeather(city: 'Mountain View');
      expect(result.temp.celsius, 282.55);
      expect(result.minTemp.celsius, 280.37);
      expect(result.maxTemp.celsius, 284.26);
      expect(result.iconUrl, 'https://openweathermap.org/img/wn/01d@2x.png');
    });

    //TODO test providers data as well
    test('repository with mocked http client, failure', () async {
      when(() => mockHttpClient.get(api.weather('Unknown City')))
          .thenAnswer((_) async => http.Response('Not found', 404));
      expect(
        () async => await weatherRepository.getWeather(city: 'Unknown City'),
        throwsA(isA<CityNotFoundException>()),
      );
    });

    test('getWeatherData success updates state and data', () async {
      when(() => mockRepository.getWeather(city: any(named: 'city')))
          .thenAnswer((_) async => expectedWeatherFromJson);
      when(() => mockRepository.getForecast(city: any(named: 'city')))
          .thenAnswer((_) async => ForecastData(entries: []));

      await weatherProvider.getWeatherData();

      expect(weatherProvider.weatherStatus, WeatherStatus.loaded);
      expect(weatherProvider.currentWeatherProvider, isNotNull);
      expect(weatherProvider.currentWeatherProvider!.temp.celsius, 282.55);
      expect(weatherProvider.errorMessage, isNull);
    });

    test('getWeatherData failure updates state and errorMessage', () async {
      when(() => mockRepository.getWeather(city: any(named: 'city')))
          .thenThrow(Exception('Failed to load weather data'));

      await weatherProvider.getWeatherData();

      expect(weatherProvider.weatherStatus, WeatherStatus.error);
      expect(weatherProvider.errorMessage, isNotNull);
    });

    test('getForecastData updates hourlyWeatherProvider', () async {
      final forecastData = ForecastData(entries: []);
      when(() => mockRepository.getForecast(city: any(named: 'city')))
          .thenAnswer((_) async => forecastData);

      await weatherProvider.getForecastData();

      expect(weatherProvider.hourlyWeatherProvider, forecastData);
    });
  });
}


