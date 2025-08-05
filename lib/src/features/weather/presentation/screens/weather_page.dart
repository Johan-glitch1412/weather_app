import 'package:flutter/material.dart';
import 'package:open_weather_example_flutter/src/constants/app_colors.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/widgets/city_search_box.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/widgets/current_weather.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/widgets/forecast_weather.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/widgets/weather_unit_toggle.dart';

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key, required this.city});
  final String city;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Ensures keyboard does not overlap input fields
      resizeToAvoidBottomInset: true,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: AppColors.rainGradient,
          ),
        ),
        child: SafeArea(
          // Wrap the entire content in LayoutBuilder to get maxHeight for scrollable layout
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Enables scrolling if keyboard appears or content overflows vertically
              return SingleChildScrollView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                // Ensures minimum height matches screen to avoid collapsing content
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: const IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Spacer(),
                        CitySearchBox(),
                        SwitchUnitsToggle(), // Allows user to toggle between Celsius and Fahrenheit
                        Spacer(),
                        CurrentWeather(), // Displays current weather conditions
                        Spacer(),
                        ForecastWeather(), // Displays upcoming forecast information
                        Spacer(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
