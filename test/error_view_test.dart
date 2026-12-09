import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recipe_explorer/widgets/error_view.dart';

void main() {
  testWidgets('ErrorView shows the message and Retry works', (tester) async {
    int retryCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorView(
            message: 'Could not load categories.',
            onRetry: () => retryCount++,
          ),
        ),
      ),
    );

    expect(find.text('Could not load categories.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    expect(retryCount, 1);
  });
}
