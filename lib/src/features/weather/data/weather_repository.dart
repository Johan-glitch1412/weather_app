import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:open_weather_example_flutter/src/api/api.dart';
import 'package:open_weather_example_flutter/src/features/weather/data/api_exception.dart';

class HttpWeatherRepository{

  late http.Client _httpClient;
  late OpenWeatherMapAPI _api;

  HttpWeatherRepository({required OpenWeatherMapAPI api,required http.Client client}){

    _httpClient = client;
    _api = api;
  }

  Future<dynamic> getWeather({String city = ""}) async{

    http.Response response = await _httpClient.get(_api.weather(city));

    _checkResponseCode(response.statusCode);

    if(response.statusCode == 200){
      dynamic jsonResponse = jsonDecode(response.body);

      return jsonResponse;
    }
  }


  Future<dynamic> getForecast({String city = ""})async{

    http.Response response = await _httpClient.get(_api.forecast(city));

    _checkResponseCode(response.statusCode);

    if(response.statusCode == 200){
      dynamic jsonResponse = jsonDecode(response.body);

      return jsonResponse;
    }

  }


  //Check city value is provided, throw an exception if not
  _checkResponseCode(int http_return_code){
    if(http_return_code == 404){
      throw CityNotFoundException();
    }else if(http_return_code == 401){
      throw InvalidApiKeyException();
    }else if(http_return_code >= 400 && http_return_code <= 500){
      throw UnknownException();
    }
  }

}