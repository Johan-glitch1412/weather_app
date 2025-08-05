import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:open_weather_example_flutter/src/api/api.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/api/api_exception.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_repository.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/current_weather/weather.dart';
import 'package:provider/provider.dart';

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

final expectedWeatherFromJson = Weather(
  weatherParams: WeatherParams(temp: 282.55, tempMin: 280.37, tempMax: 284.26),
  weatherInfo: [
    WeatherInfo(
      description: 'clear sky',
      icon: '01d',
      main: 'Clear',
    )
  ],
  dt: 1560350645,
);

void main() {
  test('repository with mocked http client, success', () async {
    final mockHttpClient = MockHttpClient();
    final api = OpenWeatherMapAPI('apiKey');
    final weatherRepository =
        HttpWeatherRepository(api: api, client: mockHttpClient);
    //TODO Mock http and ensure weather is correct
    when(() => mockHttpClient.get(api.weather('London'))).thenAnswer(
        (_) => Future.value(http.Response(encodedWeatherJsonResponse, 200)));
    final weather = await weatherRepository.getWeather(city: 'London');
    // expectations
    expect(weather, expectedWeatherFromJson);
  });

  test('repository with mocked http client, failure', () async {
    final mockHttpClient = MockHttpClient();
    final api = OpenWeatherMapAPI('apiKey');
    final weatherRepository =
        HttpWeatherRepository(api: api, client: mockHttpClient);

    // Mock 404 as per the TODO
    when(() => mockHttpClient.get(api.weather('London')))
        .thenAnswer((_) => Future.value(http.Response('{}', 404)));

    // Update expectation based on what the code is expected to throw
    expect(
        () => weatherRepository.getWeather(city: 'London'),
        throwsA(
            isA<CityNotFoundException>())); // or APIException if not defined
  });

  //TODO test providers data as well
  testWidgets('WeatherProvider updates weather data from repository',
      (tester) async {
    final mockHttpClient = MockHttpClient();
    final api = OpenWeatherMapAPI('apiKey');
    final weatherRepository =
        HttpWeatherRepository(api: api, client: mockHttpClient);

    // Mock the Weather call
    when(() => mockHttpClient.get(api.weather('London'))).thenAnswer(
        (_) async => http.Response(encodedWeatherJsonResponse, 200));

    // Mock the Forecast call
    when(() => mockHttpClient.get(api.forecast('London'))).thenAnswer(
        (_) async =>
            http.Response('{"list": []}', 200)); // mock minimal forecast

    final provider = WeatherProvider(weatherRepository);

    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: provider,
          child: Builder(builder: (context) {
            return Column(
              children: [
                Text(provider.city),
                Builder(builder: (context) {
                  final w = context.watch<WeatherProvider>();
                  return w.currentWeatherProvider != null
                      ? Text(w.currentWeatherProvider!.icon)
                      : const SizedBox();
                }),
              ],
            );
          }),
        ),
      ),
    );

    // Await fetch explicitly
    await tester.runAsync(() async {
      await provider.fetchWeather();
    });

    // Rebuild the widget tree after provider updated
    await tester.pumpAndSettle();

    // Should now see '01d'
    expect(find.text('London'), findsOneWidget);
    expect(find.text('01d'), findsOneWidget);
  });
}
