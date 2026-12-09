import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recipe_explorer/models/meal.dart';
import 'package:recipe_explorer/widgets/meal_card.dart';

void main() {
  testWidgets('MealCard shows the meal name and reacts to taps', (
    tester,
  ) async {
    int tapCount = 0;
    final meal = Meal.fromJson({
      'idMeal': '1',
      'strMeal': 'Test Soup',
      'strMealThumb': '',
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MealCard(meal: meal, onTap: () => tapCount++),
        ),
      ),
    );

    expect(find.text('Test Soup'), findsOneWidget);
    await tester.tap(find.text('Test Soup'));
    expect(tapCount, 1);
  });
}
