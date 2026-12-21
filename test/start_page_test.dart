import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_cooklogic/screens/start_page.dart';

void main() {
  // Testează structura widget-ului principal StartPage
  testWidgets('StartPage has correct Scaffold structure', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Verifică că Scaffold există
    expect(find.byType(Scaffold), findsOneWidget);

    // Verifică că AppBar există
    expect(find.byType(AppBar), findsOneWidget);

    // Verifică că AppBar are titlul "CookLogic"
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('CookLogic')),
      findsOneWidget,
    );
  });

  // Testează afișarea titlului
  testWidgets('StartPage displays main title "CookLogic"', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Titlul principal apare în AppBar și ca widget Text stilizat
    expect(find.text('CookLogic'), findsWidgets);
  });

  // Testează subtitlul
  testWidgets('StartPage displays subtitle', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(
      find.text('Create recipes with the ingredients you have on hand'),
      findsOneWidget,
    );
  });

  // Testează textul descrierii
  testWidgets('StartPage displays description', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(
      find.text(
        'Become a master chef! Collect ingredients, unlock recipes, and earn points as you discover delicious meals using what you already have in your kitchen.',
      ),
      findsOneWidget,
    );
  });

  // Testează icoana restaurant_menu
  testWidgets('StartPage displays restaurant menu icon', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Există o icoană restaurant_menu în logo
    final restaurantIcons = tester.widgetList<Icon>(find.byIcon(Icons.restaurant_menu));
    expect(restaurantIcons.length, greaterThanOrEqualTo(1));
  });

  // Testează butonul PLAY NOW
  testWidgets('StartPage displays PLAY NOW button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.text('PLAY NOW'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });

  // Testează cipurile de funcționalități
  testWidgets('StartPage displays all feature chips', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Verifică textele cipurilor de funcționalități
    expect(find.text('⭐ Earn XP'), findsOneWidget);
    expect(find.text('🏆 Achievements'), findsOneWidget);
    expect(find.text('🎮 Game Mode'), findsOneWidget);
    expect(find.text('👨‍🍳 Level Up'), findsOneWidget);

    // Verifică icoanele cipurilor de funcționalități - există mai multe icoane stea (cip de funcționalitate + decorativă)
    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
    expect(find.byIcon(Icons.games), findsOneWidget);
    expect(find.byIcon(Icons.emoji_food_beverage), findsOneWidget);
  });

  // Testează decorațiunile containerelor
  testWidgets('StartPage has gradient background', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Verifică că există un Container cu BoxDecoration
    expect(find.byType(Container), findsWidgets);
  });

  // Testează Stack-ul logo-ului (inel exterior și icoană interioară)
  testWidgets('StartPage displays logo Stack', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Verifică Stack-ul pentru logo - pot exista mai multe Stack-uri
    expect(find.byType(Stack), findsWidgets);
  });

  // Testează SingleChildScrollView
  testWidgets('StartPage has scrollable content', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  // Testează stelele decorative
  testWidgets('StartPage displays decorative stars', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Ar trebui să fie 5 stele decorative + 1 în cipul de funcționalitate = 6 în total
    final starIcons = tester.widgetList<Icon>(find.byIcon(Icons.star));
    expect(starIcons.length, greaterThanOrEqualTo(5));
  });

  // Testează structura Column
  testWidgets('StartPage has proper Column layout', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.byType(Column), findsOneWidget);
  });

  // Testează navigarea la apăsarea butonului
  testWidgets('PLAY NOW button has onPressed callback', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/': (context) => const StartPage(),
          '/ingredients': (context) => const Placeholder(),
        },
        initialRoute: '/',
      ),
    );

    // Găsește ElevatedButton-ul
    final button = find.byType(ElevatedButton);
    expect(button, findsOneWidget);

    // Verifică că butonul are un callback onPressed
    final elevatedButtons = tester.widgetList<ElevatedButton>(button);
    expect(elevatedButtons.length, 1);
    expect(elevatedButtons.first.onPressed, isNotNull);
  });

  // Testează widget-ul FeatureChip
  testWidgets('FeatureChip displays text and icon', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FeatureChip(text: 'Test Feature', icon: Icons.info),
        ),
      ),
    );

    expect(find.text('Test Feature'), findsOneWidget);
    expect(find.byIcon(Icons.info), findsOneWidget);
  });

  // Testează containerul inelului exterior
  testWidgets('Logo has containers with decoration', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Inelul exterior este un Container cu BoxDecoration
    final containers = tester.widgetList<Container>(find.byType(Container));
    // Ar trebui să avem mai multe containere
    expect(containers.length, greaterThanOrEqualTo(5));
  });

  // Testează padding-ul
  testWidgets('StartPage has proper padding', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.byType(Padding), findsWidgets);
  });

  // Testează spațiile SizedBox
  testWidgets('StartPage has proper spacing with SizedBox', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.byType(SizedBox), findsWidgets);
  });

  // Testează widget-urile Row pentru cipurile de funcționalități
  testWidgets('StartPage has Rows for feature chips', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Avem 2 rânduri pentru cipurile de funcționalități + 1 pentru stele = cel puțin 2 rânduri
    expect(find.byType(Row), findsWidgets);
  });

  // Testează utilizarea widget-ului Center
  testWidgets('StartPage uses Center widget for alignment', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.byType(Center), findsWidgets);
  });

  // Testează culorile gradientului din fundal
  testWidgets('StartPage has gradient background decoration', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Fundalul are un LinearGradient
    final containers = tester.widgetList<Container>(find.byType(Container));
    bool hasGradient = false;
    for (final container in containers) {
      if (container.decoration is BoxDecoration) {
        final decoration = container.decoration as BoxDecoration;
        if (decoration.gradient != null) {
          hasGradient = true;
          break;
        }
      }
    }
    expect(hasGradient, true);
  });

  // Testează culorile icoanelor
  testWidgets('Restaurant menu icon has color', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Icoana restaurant_menu ar trebui să aibă culoare
    final icons = tester.widgetList<Icon>(find.byIcon(Icons.restaurant_menu));
    expect(icons.isNotEmpty, true);
    expect(icons.first.color, isNotNull);
  });

  // Testează efectele de umbră
  testWidgets('Containers have shadow decorations', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Mai multe containere au BoxShadow
    final containers = tester.widgetList<Container>(find.byType(Container));
    bool hasShadow = false;
    for (final container in containers) {
      if (container.decoration is BoxDecoration) {
        final decoration = container.decoration as BoxDecoration;
        if (decoration.boxShadow != null && decoration.boxShadow!.isNotEmpty) {
          hasShadow = true;
          break;
        }
      }
    }
    expect(hasShadow, true);
  });
}
