import 'package:flutter_test/flutter_test.dart';

import 'package:recipe_explorer/models/category.dart';
import 'package:recipe_explorer/models/meal.dart';

void main() {
  test('Category.fromJson reads all fields', () {
    final category = Category.fromJson({
      'idCategory': '2',
      'strCategory': 'Chicken',
      'strCategoryThumb':
          'https://www.themealdb.com/images/category/chicken.png',
      'strCategoryDescription': 'Chicken is a type of bird.',
    });

    expect(category.id, '2');
    expect(category.name, 'Chicken');
    expect(category.imageUrl, contains('chicken.png'));
    expect(category.description, 'Chicken is a type of bird.');
  });

  test('Meal.fromJson reads a full recipe and collects ingredients', () {
    final meal = Meal.fromJson({
      'idMeal': '52772',
      'strMeal': 'Teriyaki Chicken Casserole',
      'strCategory': 'Chicken',
      'strArea': 'Japanese',
      'strInstructions': 'Preheat oven to 350° F.',
      'strMealThumb': 'https://example.com/meal.jpg',
      'strIngredient1': 'soy sauce',
      'strMeasure1': '3/4 cup',
      'strIngredient2': 'water',
      'strMeasure2': '1/2 cup',
      'strIngredient3': '', // empty: must be skipped
      'strMeasure3': '',
      'strIngredient4': null, // null: must be skipped
      'strMeasure4': null,
    });

    expect(meal.name, 'Teriyaki Chicken Casserole');
    expect(meal.area, 'Japanese');
    expect(meal.ingredients, ['3/4 cup soy sauce', '1/2 cup water']);
  });

  test('Meal.fromJson works with the short data from filter.php', () {
    // filter.php only sends these three fields.
    final meal = Meal.fromJson({
      'idMeal': '52959',
      'strMeal': 'Baked salmon with fennel & tomatoes',
      'strMealThumb': 'https://example.com/salmon.jpg',
    });

    expect(meal.id, '52959');
    expect(meal.category, ''); // missing, so it becomes empty text
    expect(meal.ingredients, isEmpty);
  });

  test('Meal uses strCountry when strArea is missing', () {
    final meal = Meal.fromJson({'strArea': null, 'strCountry': 'Belgium'});
    expect(meal.area, 'Belgium');

    // When both are there, strArea is used.
    final other = Meal.fromJson({'strArea': 'Thai', 'strCountry': 'Thailand'});
    expect(other.area, 'Thai');
  });
}
