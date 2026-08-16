import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:barcode_checker/main.dart';

void main() {
  testWidgets('Renders categories and toggles checkboxes', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the title is present.
    expect(find.text('楽器チェックリスト'), findsOneWidget);

    // Verify that categories exist.
    expect(find.text('Dr'), findsOneWidget);
    expect(find.text('Fl'), findsOneWidget);

    // Tap on the 'Dr' category to expand it.
    await tester.tap(find.text('Dr'));
    await tester.pumpAndSettle();

    // Verify that an item inside the category is displayed.
    expect(find.text('団ファゴット'), findsOneWidget);

    // Find the checkbox for '団ファゴット'
    final checkboxFinder = find.byType(Checkbox).first;
    Checkbox checkbox = tester.widget<Checkbox>(checkboxFinder);
    expect(checkbox.value, false);

    // Tap the item to toggle the checkbox
    await tester.tap(find.text('団ファゴット'));
    await tester.pumpAndSettle();

    // Verify that it is now checked.
    checkbox = tester.widget<Checkbox>(checkboxFinder);
    expect(checkbox.value, true);
  });
}
