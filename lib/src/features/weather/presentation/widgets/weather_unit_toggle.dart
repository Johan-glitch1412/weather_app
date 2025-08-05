import 'package:flutter/material.dart';
import 'package:open_weather_example_flutter/src/constants/app_colors.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:provider/provider.dart';

class SwitchUnitsToggle extends StatelessWidget {
  const SwitchUnitsToggle({super.key});

  void _onToggleChanged(BuildContext context, bool isCelsius) {
    final newUnit = isCelsius ? 'metric' : 'imperial';
    context.read<WeatherProvider>().unit = newUnit;
  }

  @override
  Widget build(BuildContext context) {
    // Updates the unit in the WeatherProvider, which will notify listeners to update the UI.
    final isCelsius = context.watch<WeatherProvider>().unit == 'metric';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          const Text("°F"),
          Switch.adaptive(
            value: isCelsius,
            onChanged: (value) => _onToggleChanged(context, value),
            activeColor: AppColors.accentColor,
            inactiveTrackColor: AppColors.accentColor,
          ),
          const Text("°C"),
        ],
      ),
    );
  }
}
