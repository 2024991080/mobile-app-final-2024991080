import 'package:flutter/material.dart';

// About screen: shows who made this app.
// It is a StatelessWidget because nothing on it ever changes.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // middle of the screen
          children: [
            // CircleAvatar shows a picture in a circle.
            // AssetImage = a picture saved inside the app, so it needs
            // no internet. (Image.network downloads a picture.)
            CircleAvatar(
              radius: 90, // the size of the circle
              backgroundImage: AssetImage('assets/images/pawan.jpg'),
            ),
            SizedBox(height: 24), // empty space
            // My name.
            Text(
              'Pawan Khadka',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),

            // My student ID.
            Text(
              'Student ID: 2024991080',
              style: TextStyle(fontSize: 18, color: Colors.blue),
            ),
            SizedBox(height: 24),

            // About the app.
            Text('Pawan Kitchen', style: TextStyle(fontSize: 18)),
            SizedBox(height: 4),
            Text(
              'Mobile App Design final project, 2026-2',
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 4),
            Text(
              'Recipes from TheMealDB',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
