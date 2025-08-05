import 'package:get_it/get_it.dart';

/// To get an API key, sign up here:
/// https://home.openweathermap.org/users/sign_up
///

final sl = GetIt.instance;

void setupInjection() {
  const weatherAPIKey = '75cbd0fb2e57a80635886078abd083de';
  sl.registerSingleton(weatherAPIKey, instanceName: 'api_key');
}
