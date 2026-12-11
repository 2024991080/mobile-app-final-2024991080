import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:recipe_explorer/main.dart';

void main() {
  testWidgets('The info button opens the About screen', (tester) async {
    await tester.pumpWidget(const PawanKitchenApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.info_outline));
    await tester.pumpAndSettle();

    expect(find.text('Pawan Khadka'), findsOneWidget);
    expect(find.text('Student ID: 2024991080'), findsOneWidget);

    // The photo is found in the assets folder.
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatar.backgroundImage, const AssetImage('assets/images/pawan.jpg'));
    expect(tester.takeException(), isNull);
  });
}
