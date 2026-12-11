import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

// Shows all meals in one category, for example "Seafood".
// The Home screen passes the category name in when it opens this screen.
class MealListScreen extends StatefulWidget {
  final String categoryName;

  const MealListScreen({super.key, required this.categoryName});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final MealApi _api = MealApi();

  List<Meal> _meals = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // widget.categoryName = the value given to MealListScreen(...)
      final meals = await _api.fetchMealsByCategory(widget.categoryName);
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Could not load meals.\nPlease check your internet connection.';
        _isLoading = false;
      });
    }
  }

  // Opens the Meal Detail screen for the tapped meal.
  void _openMeal(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MealDetailScreen(mealId: meal.id, mealName: meal.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar automatically shows a back arrow, because this screen
      // was opened with Navigator.push.
      appBar: AppBar(title: Text(widget.categoryName)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadMeals);
    }

    if (_meals.isEmpty) {
      return const Center(child: Text('No meals found in this category.'));
    }

    // RefreshIndicator = pull-to-refresh (bonus).
    // When the user pulls the list down, it runs _loadMeals again.
    return RefreshIndicator(
      onRefresh: _loadMeals,
      // ListView.builder creates one MealCard for each meal.
      child: ListView.builder(
        // Lets the user pull even when the list is short.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _meals.length,
        itemBuilder: (context, index) {
          final meal = _meals[index]; // the meal for this row
          // Tapping the row opens the full recipe.
          return MealCard(meal: meal, onTap: () => _openMeal(meal));
        },
      ),
    );
  }
}
