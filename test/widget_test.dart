// test/widget_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leave_manager/main.dart';

void main() {
  testWidgets('App loads and shows Student/Faculty tabs',
      (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(MyApp());

    // Verify the app bar title
    expect(find.text('University Leave Manager'), findsOneWidget);

    // Verify tab labels exist
    expect(find.text('Student'), findsOneWidget);
    expect(find.text('Faculty'), findsOneWidget);
  });

  testWidgets('Student form contains required fields',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    // Ensure Name field is present
    expect(find.widgetWithText(TextFormField, 'Name'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Enrollment Number'),
        findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Reason'), findsOneWidget);

    // Check for Apply button
    expect(find.widgetWithText(ElevatedButton, 'Apply'), findsOneWidget);
  });

  testWidgets('Faculty review screen shows no pending initially',
      (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());

    // Tap on Faculty tab
    await tester.tap(find.text('Faculty'));
    await tester.pumpAndSettle();

    expect(find.text('No pending applications'), findsOneWidget);
  });
}
