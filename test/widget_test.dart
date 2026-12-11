import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:recipe_explorer/main.dart';

void main() {
  // Before each test: start with an empty pretend storage.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('App opens and shows the app name', (WidgetTester tester) async {
    // Build the app and draw the first frame.
    await tester.pumpWidget(const PawanKitchenApp());

    // The app bar should show our app name.
    expect(find.text('Pawan Kitchen'), findsOneWidget);
  });

  testWidgets('Tapping a tab opens that screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PawanKitchenApp());

    // Tap the Search tab and check that the Search screen is shown.
    await tester.tap(find.byIcon(Icons.search));
    await tester.pump();
    expect(find.text('Search for meals here.'), findsOneWidget);

    // Tap the Favorites tab and check that the Favorites screen is shown.
    await tester.tap(find.byIcon(Icons.favorite));
    await tester.pumpAndSettle();
    expect(find.text('Your favorite meals will appear here.'), findsOneWidget);
  });
}
