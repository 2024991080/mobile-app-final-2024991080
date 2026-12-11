import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recipe_explorer/screens/home_screen.dart';
import 'package:recipe_explorer/screens/meal_list_screen.dart';

// Pretend answers from TheMealDB.
const oneCategory =
    '{"categories": [{"idCategory": "1", "strCategory": "Beef", '
    '"strCategoryThumb": "", "strCategoryDescription": ""}]}';
const oneMeal =
    '{"meals": [{"idMeal": "1", "strMeal": "Test Soup", "strMealThumb": "", '
    '"strInstructions": "Boil the water."}]}';

void main() {
  late List<String> requests; // the API files the app asked for
  late bool internetWorks;

  // Before each test: empty storage, no requests yet, internet is on.
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    requests = [];
    internetWorks = true;
  });

  // Runs a test with a pretend internet.
  Future<void> withFakeInternet(Future<void> Function() body) {
    return http.runWithClient(
      body,
      () => MockClient((request) async {
        final file = request.url.pathSegments.last; // e.g. "random.php"
        requests.add(file);
        // A real internet answer takes a moment.
        await Future.delayed(const Duration(milliseconds: 300));
        if (!internetWorks) return http.Response('', 500);
        return http.Response(
          file == 'categories.php' ? oneCategory : oneMeal,
          200,
        );
      }),
    );
  }

  Future<void> open(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  // Pulls the screen down with a finger.
  Future<void> pullDown(WidgetTester tester, Finder finder) async {
    await tester.fling(finder, const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
  }

  testWidgets('Random Meal opens a recipe', (tester) async {
    await withFakeInternet(() async {
      await open(tester, const HomeScreen());
      await tester.tap(find.text('Random Meal'));
      await tester.pumpAndSettle();

      expect(requests, contains('random.php'));
      expect(find.text('Boil the water.'), findsOneWidget);
    });
  });

  testWidgets('Tapping Random Meal twice opens only one recipe', (
    tester,
  ) async {
    await withFakeInternet(() async {
      await open(tester, const HomeScreen());
      await tester.tap(find.text('Random Meal'));
      await tester.tap(find.text('Random Meal'));
      await tester.pumpAndSettle();

      expect(requests.where((file) => file == 'random.php').length, 1);
    });
  });

  testWidgets('Random Meal shows a message when there is no internet', (
    tester,
  ) async {
    await withFakeInternet(() async {
      await open(tester, const HomeScreen());
      internetWorks = false;
      await tester.tap(find.text('Random Meal'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Could not load a random meal'),
        findsOneWidget,
      );

      // The internet is back: the same button works again.
      internetWorks = true;
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text('Boil the water.'), findsOneWidget);
    });
  });

  testWidgets('Pulling down on Home loads the categories again', (
    tester,
  ) async {
    await withFakeInternet(() async {
      await open(tester, const HomeScreen());
      expect(requests, ['categories.php']);

      await pullDown(tester, find.byType(GridView));
      expect(requests, ['categories.php', 'categories.php']);
      expect(find.text('Beef'), findsOneWidget);
    });
  });

  testWidgets('Pulling down on the meal list loads the meals again', (
    tester,
  ) async {
    await withFakeInternet(() async {
      await open(tester, const MealListScreen(categoryName: 'Beef'));
      expect(requests, ['filter.php']);

      await pullDown(tester, find.byType(ListView));
      expect(requests, ['filter.php', 'filter.php']);
      expect(find.text('Test Soup'), findsOneWidget);
    });
  });
}
