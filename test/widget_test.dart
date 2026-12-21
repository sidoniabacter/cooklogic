// Acesta este un test widget Flutter de bază.
//
// Pentru a interacționa cu un widget în test, folosește utilitarul WidgetTester
// din pachetul flutter_test. De exemplu, poți trimite gesturi de atingere și
// derulare. Poți folosi WidgetTester și pentru a găsi widget-uri copil în
// arborele de widget-uri, a citi texte și a verifica valorile proprietăților
// widget-urilor.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_cooklogic/main.dart';
import 'package:flutter_application_cooklogic/screens/start_page.dart';

void main() {
  testWidgets('CookLogicApp launches with StartPage', (WidgetTester tester) async {
    // Construiește aplicația și declanșează un cadru.
    await tester.pumpWidget(const CookLogicApp());

    // Verifică că aplicația pornește cu StartPage
    expect(find.byType(StartPage), findsOneWidget);
    expect(find.text('CookLogic'), findsWidgets);
  });

  testWidgets('CookLogicApp has correct MaterialApp structure', (WidgetTester tester) async {
    await tester.pumpWidget(const CookLogicApp());

    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('CookLogicApp has named routes', (WidgetTester tester) async {
    await tester.pumpWidget(const CookLogicApp());

    // Aplicația ar trebui să aibă rute definite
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
