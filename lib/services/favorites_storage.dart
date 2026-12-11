import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

// FavoritesStorage is the ONLY place in the app that saves and reads
// the favorite meals. They are saved on the phone with shared_preferences,
// so they are still there after the app is closed.
//
// shared_preferences can save a list of texts, but not Meal objects.
// So we turn each Meal into a JSON text before saving it.
class FavoritesStorage {
  // The name under which our list is saved on the phone.
  static const String _key = 'favorites';

  // Reads all the favorite meals from the phone.
  Future<List<Meal>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    // null the first time, because nothing is saved yet. Then use [].
    final List<String> texts = prefs.getStringList(_key) ?? [];
    // Turn each JSON text back into a Meal.
    return texts.map((text) => Meal.fromJson(jsonDecode(text))).toList();
  }

  // Is this meal a favorite? Gives true or false.
  Future<bool> isFavorite(String mealId) async {
    final meals = await getFavorites();
    // any = true if at least one meal in the list has this id.
    return meals.any((meal) => meal.id == mealId);
  }

  // Adds one meal to the favorites.
  Future<void> addFavorite(Meal meal) async {
    final meals = await getFavorites();
    meals.add(meal);
    await _saveFavorites(meals);
  }

  // Removes one meal from the favorites.
  Future<void> removeFavorite(String mealId) async {
    final meals = await getFavorites();
    meals.removeWhere((meal) => meal.id == mealId);
    await _saveFavorites(meals);
  }

  // Saves the whole list on the phone. It replaces the old list.
  Future<void> _saveFavorites(List<Meal> meals) async {
    final prefs = await SharedPreferences.getInstance();
    // Turn each Meal into a JSON text.
    final texts = meals.map((meal) => jsonEncode(meal.toJson())).toList();
    await prefs.setStringList(_key, texts);
  }
}
