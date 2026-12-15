import 'package:flutter/material.dart';

import '../models/meal.dart';

// One row in a list of meals: a small picture and the meal name.
// Used on the Meal List, Search and Favorites screens.
class MealCard extends StatelessWidget {
  // The meal to show in this row.
  final Meal meal;

  // What happens when the row is tapped.
  // The ? means it is optional: if it is null, tapping does nothing.
  final VoidCallback? onTap;

  const MealCard({super.key, required this.meal, this.onTap});

  @override
  Widget build(BuildContext context) {
    // Card = a white box with rounded corners and a small shadow.
    return Card(
      // margin = empty space outside the card.
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      // ListTile = a ready-made row with left, middle and right parts.
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),

        // LEFT: the meal picture.
        // ClipRRect cuts the picture to have rounded corners.
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            meal.imageUrl, // download the picture from this web address
            width: 70,
            height: 70,
            fit: BoxFit.cover, // fill the 70x70 box (may crop the edges)
            // If the picture cannot load, show a grey icon instead.
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.restaurant, size: 48, color: Colors.grey),
          ),
        ),

        // MIDDLE: the meal name, in bold text.
        title: Text(
          meal.name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),

        // RIGHT: a small arrow ">" that shows the row can be tapped.
        trailing: const Icon(Icons.chevron_right, color: Colors.orange),

        // Run the onTap function when the row is tapped.
        onTap: onTap,
      ),
    );
  }
}
