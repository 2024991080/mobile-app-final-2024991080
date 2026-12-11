import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recipe_explorer/screens/search_screen.dart';

// A pretend answer from TheMealDB with one meal.
const oneMeal =
    '{"meals": [{"idMeal": "1", "strMeal": "Test Soup", "strMealThumb": "", '
    '"strInstructions": "Boil the water."}]}';

// Opens the Search screen with a pretend internet, then runs the test.
Future<void> openSearch(
  WidgetTester tester,
  http.Response Function(http.Request request) answer,
  Future<void> Function() body,
) {
  return http.runWithClient(() async {
    await tester.pumpWidget(const MaterialApp(home: SearchScreen()));
    await body();
  }, () => MockClient((request) async => answer(request)));
}

// Types the text and presses the search button on the keyboard.
Future<void> search(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

void main() {
  // Before each test: start with an empty pretend storage.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Search sends the typed text and shows the meals', (
    tester,
  ) async {
    String? sentText;
    await openSearch(
      tester,
      (request) {
        sentText = request.url.queryParameters['s'];
        return http.Response(oneMeal, 200);
      },
      () async {
        await search(tester, ' soup ');
        expect(sentText, 'soup'); // the extra spaces are removed
        expect(find.text('Test Soup'), findsOneWidget);
      },
    );
  });

  testWidgets('The search icon button also searches', (tester) async {
    await openSearch(
      tester,
      (request) => http.Response(oneMeal, 200),
      () async {
        await tester.enterText(find.byType(TextField), 'soup');
        await tester.tap(find.byIcon(Icons.search));
        await tester.pumpAndSettle();
        expect(find.text('Test Soup'), findsOneWidget);
      },
    );
  });

  testWidgets('A message is shown when nothing is found', (tester) async {
    await openSearch(
      tester,
      (request) => http.Response('{"meals": null}', 200),
      () async {
        await search(tester, 'xyz');
        expect(find.text('No meals found for "xyz".'), findsOneWidget);
      },
    );
  });

  testWidgets('Empty text does not search', (tester) async {
    int requests = 0;
    await openSearch(
      tester,
      (request) {
        requests++;
        return http.Response(oneMeal, 200);
      },
      () async {
        await search(tester, '   ');
        expect(requests, 0);
        expect(find.text('Search for meals here.'), findsOneWidget);
      },
    );
  });

  testWidgets('Retry searches again after an error', (tester) async {
    bool internetWorks = false;
    await openSearch(
      tester,
      (request) =>
          internetWorks ? http.Response(oneMeal, 200) : http.Response('', 500),
      () async {
        await search(tester, 'soup');
        internetWorks = true;
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.text('Test Soup'), findsOneWidget);
      },
    );
  });

  testWidgets('Tapping a result opens the recipe', (tester) async {
    await openSearch(
      tester,
      (request) => http.Response(oneMeal, 200),
      () async {
        await search(tester, 'soup');
        await tester.tap(find.text('Test Soup'));
        await tester.pumpAndSettle();
        expect(find.text('Boil the water.'), findsOneWidget);
      },
    );
  });
}
