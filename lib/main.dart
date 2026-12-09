import 'package:flutter/material.dart';

import 'screens/main_navigation.dart';

// main() is where every Dart program starts.
// runApp() takes our root widget and shows it on the screen.
void main() {
  runApp(const PawanKitchenApp());
}

// The root widget of the app.
// It is a StatelessWidget because it never changes after it is built.
class PawanKitchenApp extends StatelessWidget {
  const PawanKitchenApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp sets up the app name, the theme and the first screen.
    return MaterialApp(
      title: 'Pawan Kitchen',
      debugShowCheckedModeBanner: false, // hides the red "DEBUG" ribbon
      theme: ThemeData(
        // Orange is the main colour, blue is the second colour.
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          secondary: Colors.blue,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.orange,
          foregroundColor: Colors.white,
        ),
      ),
      // The first screen is the one with the bottom navigation bar.
      home: const MainNavigation(),
    );
  }
}
