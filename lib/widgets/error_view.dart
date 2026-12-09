import 'package:flutter/material.dart';

// Shows an error message with a Retry button.
// Every screen that loads data from the internet uses this widget,
// so the error design is written only once.
class ErrorView extends StatelessWidget {
  // The text to show, for example "Could not load categories."
  final String message;

  // The function to run when Retry is tapped.
  // VoidCallback = a function that takes nothing and returns nothing.
  // The screen decides what Retry does (for example, load the data again).
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    // Center puts everything in the middle of the screen.
    return Center(
      // Padding adds empty space around the content (24 pixels).
      child: Padding(
        padding: const EdgeInsets.all(24),
        // Column puts its children on top of each other.
        child: Column(
          // min = the Column is only as tall as its children.
          mainAxisSize: MainAxisSize.min,
          children: [
            // A "no Wi-Fi" icon.
            const Icon(Icons.wifi_off, size: 64, color: Colors.orange),
            // SizedBox = empty space between two widgets.
            const SizedBox(height: 16),
            // The error message.
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            // The Retry button: an icon and a label.
            ElevatedButton.icon(
              onPressed: onRetry, // run the screen's function when tapped
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
