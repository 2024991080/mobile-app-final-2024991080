import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

// Search tab: the user types a meal name and sees the matching meals.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi _api = MealApi();

  // The controller is connected to the text field.
  // _controller.text = the text the user typed.
  final TextEditingController _controller = TextEditingController();

  // The things this screen remembers:
  List<Meal> _meals = []; // the search results
  String _searchedText = ''; // the last searched text. '' = no search yet
  bool _isLoading = false; // false at first: nothing to load yet
  String? _errorMessage; // null means "no error"

  // dispose runs when the screen is removed.
  // We clean up the controller to free memory.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    // trim() removes spaces at the start and the end.
    final text = _controller.text.trim();

    // Stop if nothing was typed, or if a search is already running.
    if (text.isEmpty || _isLoading) return;

    // Hide the keyboard, so the user can see the results.
    FocusScope.of(context).unfocus();

    // Show the spinner and hide any old error.
    setState(() {
      _searchedText = text;
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final meals = await _api.searchMeals(text);
      // If the user already left this screen, stop here.
      if (!mounted) return;
      setState(() {
        _meals = meals;
        _isLoading = false;
      });
    } catch (error) {
      // Something went wrong (for example, no internet).
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'Could not search.\nPlease check your internet connection.';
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
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          // TOP: the text field.
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              // Shows a search button on the phone's keyboard.
              textInputAction: TextInputAction.search,
              // Runs when the user presses that keyboard button.
              onSubmitted: (text) => _search(),
              decoration: InputDecoration(
                hintText: 'Type a meal name', // grey text when empty
                border: const OutlineInputBorder(),
                // The search icon on the right. Tapping it also searches.
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search, color: Colors.blue),
                  onPressed: _search,
                ),
              ),
            ),
          ),

          // BOTTOM: the results.
          // Expanded = use all the space that is left on the screen.
          Expanded(child: _buildResults()),
        ],
      ),
    );
  }

  // Chooses what to show under the text field.
  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return ErrorView(message: _errorMessage!, onRetry: _search);
    }

    // The user has not searched yet.
    if (_searchedText.isEmpty) {
      return const Center(child: Text('Search for meals here.'));
    }

    // The search worked, but no meal has this name.
    if (_meals.isEmpty) {
      return Center(child: Text('No meals found for "$_searchedText".'));
    }

    // Show one MealCard for each meal found.
    return ListView.builder(
      itemCount: _meals.length,
      itemBuilder: (context, index) {
        final meal = _meals[index]; // the meal for this row
        return MealCard(meal: meal, onTap: () => _openMeal(meal));
      },
    );
  }
}
