import 'package:flutter/material.dart';

// Search tab.
// In Milestone 8 this screen will get a text field and search results.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: const Center(
        child: Text('Search for meals here.'),
      ),
    );
  }
}
