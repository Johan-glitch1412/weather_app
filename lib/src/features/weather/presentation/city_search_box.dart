import 'package:flutter/material.dart';
import 'package:open_weather_example_flutter/src/constants/app_colors.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/current_weather.dart';
import 'package:provider/provider.dart';

class CitySearchBox extends StatefulWidget {
  const CitySearchBox({super.key});

  @override
  State<CitySearchBox> createState() => _CitySearchRowState();
}

class _CitySearchRowState extends State<CitySearchBox> {
  static const _radius = 30.0;

  late final TextEditingController _searchController = TextEditingController();
  final FocusNode _textFieldFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _searchController.text = context.read<WeatherProvider>().city;

    //Select all current text on focus for ease of deletion
    _textFieldFocus.addListener((){
      if(_textFieldFocus.hasFocus){
        _searchController.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _searchController.text.length,
        );
      }
    });

  }

  @override
  void dispose() {
    _searchController.dispose();
    _textFieldFocus.dispose();
    super.dispose();
  }

  // circular radius
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          SizedBox(
            height: _radius * 2,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    //TODO make component functional and add style
                    key: const Key("City Field"),
                    controller: _searchController,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(_radius),
                          bottomLeft: Radius.circular(_radius),
                        )
                      ),
                    ),
                    focusNode: _textFieldFocus,
                  ),
                ),
                InkWell(
                  key: const Key("Search Weather"),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.accentColor,
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(_radius),
                        bottomRight: Radius.circular(_radius),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15.0),
                      child: Text('search', style: Theme.of(context).textTheme.bodyLarge),
                    ),
                  ),
                  onTap: () async {

                    FocusScope.of(context).unfocus();
                    context.read<WeatherProvider>().city = _searchController.text;
                    //TODO search weather

                    await context.read<WeatherProvider>().getWeatherData();


                    if(context.read<WeatherProvider>().weatherDataLoadError.isEmpty) {
                      Navigator.push(
                          context, MaterialPageRoute<void>(builder: (
                          context) => const CurrentWeather(),));
                    }


                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20,),
          context.watch<WeatherProvider>().isWeatherDataLoading == true ?
          const CircularProgressIndicator() :
            context.watch<WeatherProvider>().weatherDataLoadError.isNotEmpty ?
            Text(context.read<WeatherProvider>().weatherDataLoadError,textAlign: TextAlign.center,) : const SizedBox()
        ],
      ),
    );
  }
}
