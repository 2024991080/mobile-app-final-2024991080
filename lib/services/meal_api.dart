import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';

// MealApi is the ONLY place in the app that talks to TheMealDB website.
// Screens call these methods and get back Dart objects (Category, Meal),
// never raw JSON.
class MealApi {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  // Sends a GET request and returns the JSON answer as a Map.
  // All the methods below use this helper, so the error checks
  // are written only once.
  Future<Map<String, dynamic>> _getJson(String path) async {
    final response = await http
        .get(Uri.parse('$baseUrl/$path'))
        .timeout(const Duration(seconds: 10)); // give up after 10 seconds

    if (response.statusCode != 200) {
      throw Exception('Server error: ${response.statusCode}');
    }
    return jsonDecode(response.body);
  }

  // Home screen: all meal categories.
  Future<List<Category>> fetchCategories() async {
    final data = await _getJson('categories.php');
    final List list = data['categories'] ?? [];
    return list.map((json) => Category.fromJson(json)).toList();
  }

  // Meal list screen: the meals in one category, for example "Seafood".
  // These meals only have id, name and image.
  Future<List<Meal>> fetchMealsByCategory(String categoryName) async {
    final data = await _getJson(
      'filter.php?c=${Uri.encodeQueryComponent(categoryName)}',
    );
    // When nothing is found the API sends {"meals": null}, not an empty list.
    final List list = data['meals'] ?? [];
    return list.map((json) => Meal.fromJson(json)).toList();
  }

  // Meal detail screen: the full recipe of one meal.
  // Returns null if no meal has this id.
  Future<Meal?> fetchMealDetails(String mealId) async {
    final data = await _getJson(
      'lookup.php?i=${Uri.encodeQueryComponent(mealId)}',
    );
    final List list = data['meals'] ?? [];
    if (list.isEmpty) {
      return null;
    }
    return Meal.fromJson(list.first);
  }

  // Random Meal button (bonus): one random meal.
  // The API sends a list with one meal in it, so we take the first one.
  Future<Meal> fetchRandomMeal() async {
    final data = await _getJson('random.php');
    final List list = data['meals'] ?? [];
    return Meal.fromJson(list.first);
  }

  // Search screen: meals whose name contains the search text.
  // Returns an empty list when nothing is found.
  Future<List<Meal>> searchMeals(String query) async {
    final data = await _getJson(
      'search.php?s=${Uri.encodeQueryComponent(query)}',
    );
    final List list = data['meals'] ?? [];
    return list.map((json) => Meal.fromJson(json)).toList();
  }
}
