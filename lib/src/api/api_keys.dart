import 'package:get_it/get_it.dart';
import 'package:open_weather_example_flutter/src/api/api.dart';

/// To get an API key, sign up here:
/// https://home.openweathermap.org/users/sign_up
///

final sl = GetIt.instance;

void setupInjection() {
  const apiKey = "ff54c65ee89f8db361fbe5c075fb5ec7";
  
  // Validate API key before registration
  if (apiKey.isEmpty) {
    throw Exception("OpenWeatherMap API key not configured properly");
  }
  
  sl.registerSingleton<String>(apiKey, instanceName: 'api_key');
  
  // Register the API client itself
  sl.registerSingleton<OpenWeatherMapAPI>(
    OpenWeatherMapAPI(sl<String>(instanceName: 'api_key')),
  );
}
