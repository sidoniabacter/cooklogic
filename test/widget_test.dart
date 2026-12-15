// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_cooklogic/main.dart';
import 'package:flutter_application_cooklogic/screens/start_page.dart';

void main() {
  testWidgets('CookLogicApp launches with StartPage', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CookLogicApp());

    // Verify that the app launches with StartPage
    expect(find.byType(StartPage), findsOneWidget);
    expect(find.text('CookLogic'), findsWidgets);
  });

  testWidgets('CookLogicApp has correct MaterialApp structure', (WidgetTester tester) async {
    await tester.pumpWidget(const CookLogicApp());

    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('CookLogicApp has named routes', (WidgetTester tester) async {
    await tester.pumpWidget(const CookLogicApp());

    // The app should have routes defined
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.routes, isNotNull);
    expect(materialApp.routes!.containsKey('/'), true);
    expect(materialApp.routes!.containsKey('/ingredients'), true);
  });

  testWidgets('CookLogicApp initial route is /', (WidgetTester tester) async {
    await tester.pumpWidget(const CookLogicApp());

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.initialRoute, '/');
  });

  testWidgets('CookLogicApp has theme applied', (WidgetTester tester) async {
    await tester.pumpWidget(const CookLogicApp());

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme, isNotNull);
  });

  testWidgets('StartPage is displayed as home', (WidgetTester tester) async {
    await tester.pumpWidget(const CookLogicApp());

    expect(find.byType(StartPage), findsOneWidget);
  });
}
