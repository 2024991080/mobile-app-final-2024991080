import 'package:flutter/material.dart';

// Favorites tab.
// In Milestone 9 this screen will list the meals the user saved.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: const Center(
        child: Text('Your favorite meals will appear here.'),
      ),
    );
  }
}
