import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recipe_explorer/screens/favorites_screen.dart';
import 'package:recipe_explorer/screens/meal_detail_screen.dart';

// A pretend answer from TheMealDB with one meal.
const oneMeal =
    '{"meals": [{"idMeal": "1", "strMeal": "Test Soup", "strMealThumb": "", '
    '"strInstructions": "Boil the water."}]}';

// Runs a test with a pretend internet.
Future<void> withFakeInternet(Future<void> Function() body) {
  return http.runWithClient(
    body,
    () => MockClient((request) async => http.Response(oneMeal, 200)),
  );
}

// Shows one screen. The key is new each time, so the screen starts fresh,
// like opening the app again.
Future<void> open(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(MaterialApp(key: UniqueKey(), home: screen));
  await tester.pumpAndSettle();
}

const detail = MealDetailScreen(mealId: '1', mealName: 'Test Soup');

void main() {
  // Before each test: start with an empty pretend storage.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Favorites shows a message when nothing is saved', (
    tester,
  ) async {
    await open(tester, const FavoritesScreen());
    expect(find.text('Your favorite meals will appear here.'), findsOneWidget);
  });

  testWidgets('The heart saves the meal to Favorites', (tester) async {
    await withFakeInternet(() async {
      await open(tester, detail);
      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite), findsOneWidget);

      await open(tester, const FavoritesScreen());
      expect(find.text('Test Soup'), findsOneWidget);
    });
  });

  testWidgets('The heart is still full when the recipe is opened again', (
    tester,
  ) async {
    await withFakeInternet(() async {
      await open(tester, detail);
      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pumpAndSettle();

      await open(tester, detail);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });
  });

  testWidgets('Removing a favorite updates the Favorites list', (tester) async {
    await withFakeInternet(() async {
      await open(tester, detail);
      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pumpAndSettle();

      // Open the recipe from Favorites, remove it, and go back.
      await open(tester, const FavoritesScreen());
      await tester.tap(find.text('Test Soup'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Test Soup'), findsNothing);
      expect(
        find.text('Your favorite meals will appear here.'),
        findsOneWidget,
      );
    });
  });
}
