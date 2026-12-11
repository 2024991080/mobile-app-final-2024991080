import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recipe_explorer/screens/meal_detail_screen.dart';
import 'package:recipe_explorer/screens/meal_list_screen.dart';

// A pretend recipe, in the same shape that TheMealDB sends.
const recipe = {
  'idMeal': '1',
  'strMeal': 'Test Soup',
  'strMealThumb': '',
  'strCategory': 'Starter',
  'strArea': 'Nepali',
  'strInstructions': 'Boil the water.',
  'strIngredient1': 'water',
  'strMeasure1': '2 cups',
};

// Runs a test with a pretend internet, so it works without Wi-Fi.
Future<void> withFakeInternet(
  http.Response Function(http.Request request) answer,
  Future<void> Function() body,
) {
  return http.runWithClient(
    body,
    () => MockClient((request) async => answer(request)),
  );
}

const detailScreen = MaterialApp(
  home: MealDetailScreen(mealId: '1', mealName: 'Test Soup'),
);

void main() {
  // Before each test: start with an empty pretend storage.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Detail screen shows the full recipe', (tester) async {
    await withFakeInternet(
      (request) => http.Response(
        jsonEncode({
          'meals': [recipe],
        }),
        200,
      ),
      () async {
        await tester.pumpWidget(detailScreen);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.text('Starter · Nepali'), findsOneWidget);
        expect(find.text('2 cups water'), findsOneWidget);
        expect(find.text('Boil the water.'), findsOneWidget);
      },
    );
  });

  testWidgets('Retry loads the recipe after an error', (tester) async {
    bool internetWorks = false;
    await withFakeInternet(
      (request) => internetWorks
          ? http.Response(
              jsonEncode({
                'meals': [recipe],
              }),
              200,
            )
          : http.Response('', 500),
      () async {
        await tester.pumpWidget(detailScreen);
        await tester.pumpAndSettle();
        expect(find.text('Retry'), findsOneWidget);

        internetWorks = true;
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(find.text('Boil the water.'), findsOneWidget);
      },
    );
  });

  testWidgets('Detail screen says when the meal does not exist', (
    tester,
  ) async {
    await withFakeInternet(
      (request) => http.Response('{"meals": null}', 200),
      () async {
        await tester.pumpWidget(detailScreen);
        await tester.pumpAndSettle();
        expect(find.text('Recipe not found.'), findsOneWidget);
      },
    );
  });

  testWidgets('Tapping a meal in the list opens its recipe', (tester) async {
    await withFakeInternet(
      (request) => http.Response(
        jsonEncode({
          'meals': [recipe],
        }),
        200,
      ),
      () async {
        await tester.pumpWidget(
          const MaterialApp(home: MealListScreen(categoryName: 'Starter')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Test Soup'));
        await tester.pumpAndSettle();
        expect(find.text('Boil the water.'), findsOneWidget);
      },
    );
  });
}
