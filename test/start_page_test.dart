import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_cooklogic/start_page.dart';

void main() {
  testWidgets('StartPage displays welcome message', (WidgetTester tester) async {
    // Build the StartPage widget
    await tester.pumpWidget(const MaterialApp(
      home: StartPage(),
    ));

    // Verify that the welcome text is displayed
    expect(find.text('Welcome to CookLogic'), findsOneWidget);
  });

  testWidgets('StartPage displays description', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: StartPage(),
    ));

    // Verify the description text
    expect(
      find.text('Create recipes with the ingredients you have on hand'),
      findsOneWidget,
    );
  });

  testWidgets('StartPage displays app bar with title', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: StartPage(),
    ));

    // Verify the app bar title
    expect(find.text('CookLogic'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
  });

  testWidgets('StartPage displays restaurant icon', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: StartPage(),
    ));

    // Verify the icon is displayed
    expect(find.byIcon(Icons.restaurant_menu), findsOneWidget);
  });

  testWidgets('StartPage has proper layout structure', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: StartPage(),
    ));

    // Verify the Scaffold structure
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(Column), findsOneWidget);
    // MaterialApp adds its own Padding and Center widgets, so we check for at least one
    expect(find.byType(Padding), findsWidgets);
    expect(find.byType(Center), findsWidgets);
  });
}
