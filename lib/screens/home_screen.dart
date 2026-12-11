import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import 'about_screen.dart';
import 'meal_detail_screen.dart';
import 'meal_list_screen.dart';

// Home tab: shows all meal categories in a grid.
// It is a StatefulWidget because the screen changes:
// first "loading", then either the grid or an error message.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final MealApi _api = MealApi();

  // The four things this screen remembers:
  List<Category> _categories = []; // the data, once it has arrived
  bool _isLoading = true; // true while we wait for the internet
  String? _errorMessage; // null means "no error"
  bool _isLoadingRandom = false; // true while we wait for a random meal

  // initState runs ONCE, when the screen is first created.
  // It is the right place to start loading data.
  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    // Show the loading spinner and hide any old error.
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final categories = await _api.fetchCategories();
      // The user may have left this screen while we were waiting.
      // If so, the screen no longer exists and we must not call setState.
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _isLoading = false;
      });
    } catch (error) {
      // Something went wrong (for example, no internet).
      // We catch the error so the app does not crash.
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not load categories.\nPlease check your internet connection.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pawan Kitchen'),
        // actions = the buttons on the right side of the top bar.
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _openAbout,
          ),
        ],
      ),
      body: _buildBody(),
      // The round-edged button that floats at the bottom right.
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.casino), // a dice
        label: const Text('Random Meal'),
        onPressed: _openRandomMeal,
      ),
    );
  }

  // Chooses what to show: spinner, error, or the grid.
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _loadCategories);
    }

    // RefreshIndicator = pull-to-refresh (bonus).
    // When the user pulls the grid down, it runs _loadCategories again.
    return RefreshIndicator(
      onRefresh: _loadCategories,
      child: GridView.builder(
        // Lets the user pull even when there are only a few items.
        physics: const AlwaysScrollableScrollPhysics(),
        // More space at the bottom (88), so the Random Meal button
        // does not cover the last category.
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
        itemCount: _categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // 2 items in each row
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          return _buildCategoryCard(_categories[index]);
        },
      ),
    );
  }

  // Runs when the Random Meal button is tapped (bonus).
  Future<void> _openRandomMeal() async {
    // Stop if we are already waiting, so a double tap opens only one recipe.
    if (_isLoadingRandom) return;
    setState(() {
      _isLoadingRandom = true;
    });

    try {
      final meal = await _api.fetchRandomMeal();
      // If the user already left this screen, stop here.
      if (!mounted) return;
      // Open the same recipe screen that the meal list uses.
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              MealDetailScreen(mealId: meal.id, mealName: meal.name),
        ),
      );
    } catch (error) {
      // Something went wrong (for example, no internet).
      if (!mounted) return;
      // A SnackBar is a short message at the bottom of the screen.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not load a random meal. '
            'Please check your internet connection and try again.',
          ),
        ),
      );
    }

    // We are finished waiting, so the button works again.
    setState(() {
      _isLoadingRandom = false;
    });
  }

  // Opens the About screen.
  void _openAbout() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AboutScreen()),
    );
  }

  // Opens the Meal List screen for the tapped category.
  void _openCategory(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealListScreen(categoryName: category.name),
      ),
    );
  }

  // One square in the grid: the category image and its name.
  Widget _buildCategoryCard(Category category) {
    return Card(
      clipBehavior: Clip.antiAlias,
      // InkWell makes its child tappable and shows a ripple effect.
      child: InkWell(
        onTap: () => _openCategory(category),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Image.network(
                  category.imageUrl,
                  fit: BoxFit.contain,
                  // If the image cannot load, show an icon instead of an error.
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.restaurant,
                    size: 48,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: Colors.blue,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                category.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
