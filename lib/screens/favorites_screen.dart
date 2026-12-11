import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

// Favorites tab: shows the meals the user saved with the heart.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage _storage = FavoritesStorage();

  List<Meal> _meals = []; // the saved meals
  bool _isLoading = true; // true while we read them from the phone

  // Runs when the Favorites tab is opened.
  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  // Reads the saved meals from the phone. No internet is needed.
  Future<void> _loadFavorites() async {
    final meals = await _storage.getFavorites();
    // If the user already left this screen, stop here.
    if (!mounted) return;
    setState(() {
      _meals = meals;
      _isLoading = false;
    });
  }

  // Opens the recipe of the tapped meal.
  Future<void> _openMeal(Meal meal) async {
    // await = wait here until the user comes back from the recipe.
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MealDetailScreen(mealId: meal.id, mealName: meal.name),
      ),
    );
    // The user may have removed this meal, so read the list again.
    _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: _buildBody(),
    );
  }

  // Chooses what to show: spinner, "nothing saved", or the list.
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_meals.isEmpty) {
      return const Center(child: Text('Your favorite meals will appear here.'));
    }

    // Show one MealCard for each saved meal.
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _meals.length,
      itemBuilder: (context, index) {
        final meal = _meals[index]; // the meal for this row
        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
    );
  }
}
