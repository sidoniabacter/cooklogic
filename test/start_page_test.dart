import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_cooklogic/screens/start_page.dart';

void main() {
  // Test the main StartPage widget structure
  testWidgets('StartPage has correct Scaffold structure', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Verify Scaffold exists
    expect(find.byType(Scaffold), findsOneWidget);

    // Verify AppBar exists
    expect(find.byType(AppBar), findsOneWidget);

    // Verify AppBar has title "CookLogic"
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('CookLogic')),
      findsOneWidget,
    );
  });

  // Test the title display
  testWidgets('StartPage displays main title "CookLogic"', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // The main title appears in AppBar and as a styled Text widget
    expect(find.text('CookLogic'), findsWidgets);
  });

  // Test the subtitle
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

  // Test the description text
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

  // Test the restaurant menu icon
  testWidgets('StartPage displays restaurant menu icon', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // There's one restaurant_menu icon in the logo
    final restaurantIcons = tester.widgetList<Icon>(find.byIcon(Icons.restaurant_menu));
    expect(restaurantIcons.length, greaterThanOrEqualTo(1));
  });

  // Test the PLAY NOW button
  testWidgets('StartPage displays PLAY NOW button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.text('PLAY NOW'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  });

  // Test the feature chips
  testWidgets('StartPage displays all feature chips', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Check for feature chip text
    expect(find.text('⭐ Earn XP'), findsOneWidget);
    expect(find.text('🏆 Achievements'), findsOneWidget);
    expect(find.text('🎮 Game Mode'), findsOneWidget);
    expect(find.text('👨‍🍳 Level Up'), findsOneWidget);

    // Check for feature chip icons - there are multiple star icons (feature chip + decorative)
    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
    expect(find.byIcon(Icons.games), findsOneWidget);
    expect(find.byIcon(Icons.emoji_food_beverage), findsOneWidget);
  });

  // Test the container decorations
  testWidgets('StartPage has gradient background', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Verify Container with BoxDecoration exists
    expect(find.byType(Container), findsWidgets);
  });

  // Test the logo stack (outer ring and inner icon)
  testWidgets('StartPage displays logo Stack', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Verify Stack for the logo - there may be multiple Stacks
    expect(find.byType(Stack), findsWidgets);
  });

  // Test SingleChildScrollView
  testWidgets('StartPage has scrollable content', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  // Test decorative stars
  testWidgets('StartPage displays decorative stars', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // There should be 5 decorative stars + 1 in feature chip = 6 total
    final starIcons = tester.widgetList<Icon>(find.byIcon(Icons.star));
    expect(starIcons.length, greaterThanOrEqualTo(5));
  });

  // Test Column structure
  testWidgets('StartPage has proper Column layout', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.byType(Column), findsOneWidget);
  });

  // Test navigation on button press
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

    // Find the ElevatedButton
    final button = find.byType(ElevatedButton);
    expect(button, findsOneWidget);

    // Verify the button has an onPressed callback
    final elevatedButtons = tester.widgetList<ElevatedButton>(button);
    expect(elevatedButtons.length, 1);
    expect(elevatedButtons.first.onPressed, isNotNull);
  });

  // Test FeatureChip widget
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

  // Test the outer ring container
  testWidgets('Logo has containers with decoration', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // The outer ring is a Container with BoxDecoration
    final containers = tester.widgetList<Container>(find.byType(Container));
    // We should have multiple containers
    expect(containers.length, greaterThanOrEqualTo(5));
  });

  // Test padding
  testWidgets('StartPage has proper padding', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.byType(Padding), findsWidgets);
  });

  // Test SizedBox spacers
  testWidgets('StartPage has proper spacing with SizedBox', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.byType(SizedBox), findsWidgets);
  });

  // Test Row widgets for feature chips
  testWidgets('StartPage has Rows for feature chips', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // We have 2 rows for feature chips + 1 for stars = at least 2 rows
    expect(find.byType(Row), findsWidgets);
  });

  // Test Center widget usage
  testWidgets('StartPage uses Center widget for alignment', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    expect(find.byType(Center), findsWidgets);
  });

  // Test gradient colors in background
  testWidgets('StartPage has gradient background decoration', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // The background has a LinearGradient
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

  // Test icon colors
  testWidgets('Restaurant menu icon has color', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // The restaurant menu icon should be colored
    final icons = tester.widgetList<Icon>(find.byIcon(Icons.restaurant_menu));
    expect(icons.isNotEmpty, true);
    expect(icons.first.color, isNotNull);
  });

  // Test shadow effects
  testWidgets('Containers have shadow decorations', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StartPage(),
      ),
    );

    // Multiple containers have BoxShadow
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
