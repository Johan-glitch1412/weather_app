import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_weather_example_flutter/src/classes/forecast.dart';
import 'package:open_weather_example_flutter/src/classes/weatherdata.dart';
import 'package:open_weather_example_flutter/src/constants/app_colors.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/weather_icon_image.dart';
import 'package:provider/provider.dart';

class CurrentWeather extends StatefulWidget {
  const CurrentWeather({super.key});

  @override
  State<CurrentWeather> createState() => _CurrentWeatherState();
}

class _CurrentWeatherState extends State<CurrentWeather> {
  //const CurrentWeather({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          Row(
            children: [
              const Text("°F",style: TextStyle(color: Colors.white),),
              Switch(
                  value: context.watch<WeatherProvider>().showCelsius,
                  onChanged: (val){
                    context.read<WeatherProvider>().setShowCelsius(val);
                  },
                  inactiveThumbColor: AppColors.rainBlueDark,
                  activeTrackColor: AppColors.rainBlueDark,
              ),
              const Text("°C",style: TextStyle(color: Colors.white),),
            ],
          )
        ],
      ),
      body: Selector<WeatherProvider, (String city, WeatherData weatherData, bool isLoading, String errorMsg)>(
          selector: (context, provider) =>
              (provider.city, provider.currentWeatherProvider, provider.isWeatherDataLoading, provider.weatherDataLoadError),
          builder: (context, data, _) {

            return Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: AppColors.rainGradient,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Text(data.$1,
                      style: Theme
                          .of(context)
                          .textTheme
                          .headlineMedium),
                  //TODO account for null, errors and loading states

                  data.$3 ? const SizedBox(height: 180,width: 180, child: Center(child: CircularProgressIndicator(),)) :
                  (data.$4.isNotEmpty || !data.$2.temp.celsius.isFinite) ? SizedBox(
                    height: 140,
                    width: 140,
                    child: Text(
                        data.$4.isNotEmpty ? 'Error: ${data.$4}' :
                        !data.$2.temp.celsius.isFinite ? 'No data available.' : ''
                    ),
                  ) :
                  CurrentWeatherContents(data: data.$2),
                  const SizedBox(
                    height: 40,
                  ),
                  const CurrentForecastContents(),
                ],
              ),
            );
          }),
    );
  }
}

class CurrentWeatherContents extends StatelessWidget {
  const CurrentWeatherContents({super.key, required this.data});

  final WeatherData data;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    bool showCelsius = context.watch<WeatherProvider>().showCelsius;

    final temp = (showCelsius ? data.temp.celsius : data.temp.fahrenheit).toInt().toString();
    final minTemp = (showCelsius ? data.minTemp.celsius : data.minTemp.fahrenheit).toInt().toString();
    final maxTemp = (showCelsius ? data.maxTemp.celsius : data.maxTemp.fahrenheit).toInt().toString();
    final highAndLow = 'H:$maxTemp° L:$minTemp°${showCelsius ? 'C' : 'F'}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        WeatherIconImage(iconUrl: data.iconUrl, size: 120),
        Text(temp, style: textTheme.displayMedium),
        Text(highAndLow, style: textTheme.bodyMedium),
      ],
    );
  }
}

class CurrentForecastContents extends StatelessWidget {
  const CurrentForecastContents({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<WeatherProvider, (String city, ForecastData forecastData, bool isLoading, String errorMsg, bool showCelsius)>(
        selector: (context, provider) =>
            (provider.city, provider.hourlyWeatherProvider, provider.isForecastDataLoading, provider.forecastDataLoadError,provider.showCelsius),
        builder: (context, data, _) {

          if(data.$3){
            return const Center(child: CircularProgressIndicator(),);
          } else if (data.$4.isNotEmpty) {
            return Center(child: Text('Error: ${data.$4}'));
          } else if (data.$2.getForecastList().isEmpty) {
          return const Center(child: Text('No data available.'));
          }else {
            return Column(
              children: [
                const Text("Forecast", style: TextStyle(fontSize: 16),),
                const SizedBox(height: 20,),
                Container(
                  height: 150,
                  width: MediaQuery
                      .of(context)
                      .size
                      .width,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: data.$2
                        .getForecastList()
                        .length,
                    itemBuilder: (context, index) {
                      WeatherData item = data.$2.getForecastList()[index];
                      DateTime weatherDateTime = DateTime
                          .fromMillisecondsSinceEpoch(
                          (item.timestamp * 1000).toInt(), isUtc: true);

                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(DateFormat('E\nHH:00').format(weatherDateTime),
                              textAlign: TextAlign.center,),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: WeatherIconImage(
                                  iconUrl: item.iconUrl, size: 40),
                            ),
                            Text((data.$5 ? item.temp.celsius : item.temp.fahrenheit)
                                .toInt().toString() + "°" + (data.$5 ? "C" : "F")),
                          ],
                        ),
                      );
                    },
                  ),
                )
              ],
            );
          }
        });
  }
}
