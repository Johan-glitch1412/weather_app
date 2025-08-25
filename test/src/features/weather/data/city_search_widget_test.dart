import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:open_weather_example_flutter/src/api/api_keys.dart';
import 'package:open_weather_example_flutter/src/features/weather/application/providers.dart';
import 'package:open_weather_example_flutter/src/features/weather/presentation/weather_page.dart';
import 'package:provider/provider.dart';

class MockNavigatorObserver extends Mock implements NavigatorObserver{}

class MockWeatherProvider extends Mock implements WeatherProvider {}

class FakeRoute extends Fake implements Route<dynamic> {}

late MockNavigatorObserver mockObserver;
late MockWeatherProvider mockWeatherProvider;

void main(){

  setUpAll(() {

    setupInjection();

    registerFallbackValue(FakeRoute()); // Example for MaterialPageRoute
    // Register other custom route types as needed

    mockObserver = MockNavigatorObserver();
    mockWeatherProvider = MockWeatherProvider();

  });

  testWidgets("Test 'city search box' widgets", (WidgetTester tester) async {


    //Get widgets
    final searchField = find.byKey(const ValueKey("City Field"));
    final searchButton = find.byKey(const ValueKey("Search Weather"));
    
    
    await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<WeatherProvider>.value(value: WeatherProvider()),
          ],
          child: MaterialApp(home: const WeatherPage(city: "Mountain View"),navigatorObservers: [mockObserver],)
        ),
      );
    expect(searchField, findsOneWidget);
    expect(searchButton, findsOneWidget);
    await tester.enterText(searchField,"Mountain View");
    await tester.tap(searchButton);
    await tester.pumpAndSettle();
    verify(() => mockObserver.didPush(any(), any())).called(1);


  });

}