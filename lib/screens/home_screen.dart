import 'package:flutter/material.dart';

// Home tab.
// In Milestone 5 this screen will show the grid of meal categories.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pawan Kitchen')),
      body: const Center(
        child: Text('Categories will appear here.'),
      ),
    );
  }
}
