import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:open_weather_example_flutter/src/api/api.dart';
import 'package:open_weather_example_flutter/src/api/api_keys.dart';
import 'package:open_weather_example_flutter/src/classes/weatherdata.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/api_exception.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_repository.dart';

class MockHttpClient extends Mock implements http.Client {}

class MockUri extends Fake implements Uri {}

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
/*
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
);*/

void main() {

  group("Mockit test", () {
    setUp(() {
      registerFallbackValue(Uri.parse(''));
      /*mockHttpClient = MockHttpClient();
    api = OpenWeatherMapAPI('apiKey');
    weatherRepository = HttpWeatherRepository(api: api, client: mockHttpClient);*/
    });


    test('repository with mocked http client, success', () async {
      final mockHttpClient = MockHttpClient();
      final api = OpenWeatherMapAPI('apiKey');
      final weatherRepository = HttpWeatherRepository(
          api: api, client: mockHttpClient);
      //TODO Mock http and ensure weather is correct

      when(() => mockHttpClient.get(any()))
          .thenAnswer((answer) async {
        return http.Response(encodedWeatherJsonResponse, 200);
      });

      final response = await weatherRepository.getWeather(
          city: "Mountain View");

      expect(response["main"]["temp"].toString(), "282.55");
    });

    test('repository with mocked http client, failure', () async {
      final mockHttpClient = MockHttpClient();
      final api = OpenWeatherMapAPI('apiKey');
      final weatherRepository = HttpWeatherRepository(
          api: api, client: mockHttpClient);
      //TODO Mock http 404 and ensure api returns CityNotFoundException

      when(() => mockHttpClient.get(any()))
          .thenAnswer((answer) async {
        return http.Response('Not Found', 404);
      });

      await expectLater(weatherRepository.getWeather(city: "MockCity"), throwsA(isA<CityNotFoundException>()));

    });
  });

  //TODO test providers data as well
  group("Test providers",(){

    var weatherProvider;
    setUp(() {
      setupInjection();
      weatherProvider = WeatherProvider();
    });

    test('weather provider test, success', () async {

      expect(weatherProvider.isWeatherDataLoading, false);
      expect(weatherProvider.weatherDataLoadError.isEmpty, true);

      weatherProvider.city = "Mountain View";
      expect(weatherProvider.city, "Mountain View");


      await weatherProvider.getWeatherData();

      expect(weatherProvider.currentWeatherProvider, isA<WeatherData>());
      expect(weatherProvider.currentWeatherProvider.temp.celsius.isFinite,true);
      expect(weatherProvider.currentWeatherProvider.temp.fahrenheit.isFinite,true);
    });

  });
}
