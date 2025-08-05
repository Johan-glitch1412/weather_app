library forecast;

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:open_weather_example_flutter/src/features/weather/model/current_weather/weather.dart';

part 'forecast.freezed.dart';
part 'forecast.g.dart';

@freezed
class Forecast with _$Forecast {
  factory Forecast({
    required List<Weather> list,
  }) = _Forecast;

  factory Forecast.fromJson(Map<String, dynamic> json) =>
      _$ForecastFromJson(json);
}
