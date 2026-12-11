import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';

// Shows the full recipe of one meal:
// big picture, name, category, country, ingredients and instructions.
// The Meal List screen gives us the id and name of the tapped meal.
class MealDetailScreen extends StatefulWidget {
  final String mealId; // used to download the recipe
  final String mealName; // used as the title, while the recipe is loading

  const MealDetailScreen({
    super.key,
    required this.mealId,
    required this.mealName,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();
  final FavoritesStorage _storage = FavoritesStorage();

  // The four things this screen remembers:
  Meal? _meal; // the recipe. The ? means it can be null (not loaded yet)
  bool _isLoading = true; // true while we wait for the internet
  String? _errorMessage; // null means "no error"
  bool _isFavorite = false; // true = full heart, false = empty heart

  // Runs ONCE, when the screen opens: start downloading the recipe.
  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  Future<void> _loadMeal() async {
    // Show the spinner and hide any old error.
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Ask the API for the recipe with this id, and wait for the answer.
      final meal = await _api.fetchMealDetails(widget.mealId);
      // Ask the phone if this meal is already saved.
      final isFavorite = await _storage.isFavorite(widget.mealId);
      // If the user already left this screen, stop here.
      if (!mounted) return;
      setState(() {
        _meal = meal; // null if no meal has this id
        _isFavorite = isFavorite;
        _isLoading = false;
      });
    } catch (error) {
      // Something went wrong (for example, no internet).
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not load the recipe.\nPlease check your internet connection.';
        _isLoading = false;
      });
    }
  }

  // Runs when the heart is tapped: adds or removes the favorite.
  Future<void> _toggleFavorite(Meal meal) async {
    // Change the heart first, so the user sees it immediately.
    // ! means "not": true becomes false, and false becomes true.
    setState(() {
      _isFavorite = !_isFavorite;
    });

    // Then save the change on the phone.
    if (_isFavorite) {
      await _storage.addFavorite(meal);
    } else {
      await _storage.removeFavorite(meal.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final meal = _meal; // null while the recipe is loading

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealName),
        // actions = the buttons on the right side of the top bar.
        actions: [
          // Show the heart only when the recipe has loaded.
          if (meal != null)
            IconButton(
              // Full heart = favorite, empty heart = not a favorite.
              icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
              onPressed: () => _toggleFavorite(meal),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  // Chooses what to show: spinner, error, "not found", or the recipe.
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadMeal);
    }

    // Copy _meal into a local variable. After the null check below,
    // Dart knows that "meal" is not null, so we can use meal.name etc.
    final meal = _meal;
    if (meal == null) {
      return const Center(child: Text('Recipe not found.'));
    }

    return _buildRecipe(meal);
  }

  // The recipe page.
  Widget _buildRecipe(Meal meal) {
    // SingleChildScrollView lets the user scroll when the page is too long.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // start = left side
        children: [
          // The big picture at the top.
          Image.network(
            meal.imageUrl,
            width: double.infinity, // as wide as the screen
            height: 250,
            fit: BoxFit.cover, // fill the box (may crop the edges)
            // If the picture cannot load, show a grey icon instead.
            errorBuilder: (context, error, stackTrace) => const SizedBox(
              width: double.infinity,
              height: 250,
              child: Icon(Icons.restaurant, size: 80, color: Colors.grey),
            ),
          ),

          // All the text, with empty space around it.
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // The meal name.
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),

                // Category and country, for example "Chicken · Japanese".
                Text(
                  '${meal.category} · ${meal.area}',
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),

                // The ingredients.
                _buildSectionTitle('Ingredients'),
                // This "for" loop makes one row for each ingredient.
                for (final ingredient in meal.ingredients)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    // Row puts its children next to each other.
                    child: Row(
                      children: [
                        const Icon(Icons.circle, size: 8, color: Colors.orange),
                        const SizedBox(width: 12),
                        // Expanded = use the rest of the row, so a long
                        // text goes to the next line.
                        Expanded(
                          child: Text(
                            ingredient,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),

                // The cooking instructions.
                _buildSectionTitle('Instructions'),
                Text(
                  meal.instructions,
                  // height: 1.5 = more space between the lines.
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // A blue title. Used twice, so we write its design only once.
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }
}
