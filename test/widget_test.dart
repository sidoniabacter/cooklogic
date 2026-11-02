// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_cooklogic/main.dart';
import 'package:flutter_application_cooklogic/start_page.dart';

void main() {
  testWidgets('StartPage displays welcome message', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MaterialApp(
      home: StartPage(),
    ));

    // Verify that the welcome text is displayed
    expect(find.text('Welcome to CookLogic'), findsOneWidget);
    expect(find.text('Create recipes with the ingredients you have on hand'), findsOneWidget);
  });

  testWidgets('CookLogicApp launches correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CookLogicApp());

    // Verify that the app launches with StartPage
    expect(find.text('Welcome to CookLogic'), findsOneWidget);
  });
}
