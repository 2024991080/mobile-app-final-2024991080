import 'package:flutter_test/flutter_test.dart';

import 'package:recipe_explorer/main.dart';

void main() {
  testWidgets('App opens and shows the app name', (WidgetTester tester) async {
    // Build the app and draw the first frame.
    await tester.pumpWidget(const PawanKitchenApp());

    // The app bar should show our app name.
    expect(find.text('Pawan Kitchen'), findsOneWidget);
  });
}
