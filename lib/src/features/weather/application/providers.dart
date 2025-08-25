import 'package:flutter/cupertino.dart';
import 'package:open_weather_example_flutter/src/api/api.dart';
import 'package:open_weather_example_flutter/src/api/api_keys.dart';
import 'package:open_weather_example_flutter/src/classes/forecast.dart';
import 'package:open_weather_example_flutter/src/classes/temperature.dart';
import 'package:open_weather_example_flutter/src/classes/weatherdata.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/api_exception.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/weather_repository.dart';
import 'package:http/http.dart' as http;


class WeatherProvider extends ChangeNotifier {
  HttpWeatherRepository repository = HttpWeatherRepository(
    api: OpenWeatherMapAPI(sl<String>(instanceName: 'api_key')),
    client: http.Client(),
  );

  String city = 'London';
  late WeatherData currentWeatherProvider;
  late ForecastData hourlyWeatherProvider;

  bool isWeatherDataLoading = false;
  bool isForecastDataLoading = false;

  String weatherDataLoadError = "";
  String forecastDataLoadError = "";

  bool showCelsius = true;

  Future<void> getWeatherData() async {

    //Weather data load start, notify
    isWeatherDataLoading = true;
    weatherDataLoadError = "";
    notifyListeners();

    try {
      final weather = await repository.getWeather(city: city);
      //TODO set the weather and fetch forecast after

      currentWeatherProvider = WeatherData(
          temp: Temperature(celsius: weather["main"]["temp"]),
          minTemp: Temperature(celsius: weather["main"]["temp_min"]),
          maxTemp: Temperature(celsius: weather["main"]["temp_max"]),
          timestamp: weather["dt"],
          iconUrl: "http://openweathermap.org/img/w/${weather["weather"][0]["icon"]}.png"
      );

      await getForecastData();

    }catch(e){
      weatherDataLoadError = "Something went wrong. Weather data could not load.";
      if(e.toString().contains("Failed host lookup")){
        throw NoInternetConnectionException();
      }
    }finally{
      isWeatherDataLoading = false;
      notifyListeners();
    }
  }

  Future<void> getForecastData() async {

    //Forecast data load start, notify
    isForecastDataLoading = true;
    forecastDataLoadError = "";
    notifyListeners();

    final forecast = await repository.getForecast(city: city);
    //TODO set the forecast

    try{

      List forecastDataList = (forecast["list"] as List);

      hourlyWeatherProvider = ForecastData();

      for(int i = 0; i < forecastDataList.length; i++){

        hourlyWeatherProvider.addWeatherData(WeatherData(
            temp: Temperature(celsius:  forecastDataList[i]["main"]["temp"]),
            minTemp: Temperature(celsius:  forecastDataList[i]["main"]["temp_min"]),
            maxTemp: Temperature(celsius:  forecastDataList[i]["main"]["temp_max"]),
            timestamp: forecastDataList[i]["dt"],
            iconUrl: "http://openweathermap.org/img/w/${forecastDataList[i]["weather"][0]["icon"]}.png"
        ));

      }

    }catch(e){
      weatherDataLoadError = "Somethhing went wrong. Forecast data could not load.";
      if(e.toString().contains("Failed host lookup")){
        throw NoInternetConnectionException();
      }
    }finally{
      isForecastDataLoading = false;
      notifyListeners();
    }
  }

  void setShowCelsius(bool val) {
    showCelsius = val;
    notifyListeners();
  }
}





