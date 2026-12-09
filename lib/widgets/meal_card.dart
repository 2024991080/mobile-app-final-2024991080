import 'package:flutter/material.dart';

import '../models/meal.dart';

// One row in a list of meals: a small picture and the meal name.
// Used on the Meal List, Search and Favorites screens.
class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback? onTap; // what happens when the row is tapped

  const MealCard({super.key, required this.meal, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8), // rounded corners
          child: Image.network(
            meal.imageUrl,
            width: 70,
            height: 70,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.restaurant, size: 48, color: Colors.grey),
          ),
        ),
        title: Text(
          meal.name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.orange),
        onTap: onTap,
      ),
    );
  }
}
