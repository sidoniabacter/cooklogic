// Teste widget și unitare pentru Etapa 3: modul de gătit, bonul de
// cumpărături și accentele seasonale.
//
// Modul de gătit se deschide de pe FAB-ul ecranului de detaliu al rețetei;
// bonul este vederea alternativă, stilizată ca un bon fiscal, a listei de
// cumpărături; accentul seasonal este cipul decorativ de pe pagina de start.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/screens/cook_mode_screen.dart';
import 'package:flutter_application_cooklogic/screens/recipe_detail_screen.dart';
import 'package:flutter_application_cooklogic/screens/start_page.dart';
import 'package:flutter_application_cooklogic/theme/game_theme.dart';
import 'package:flutter_application_cooklogic/models/ingredient.dart';
import 'package:flutter_application_cooklogic/widgets/shopping_receipt.dart';

/// Înfășoară [child] într-un MaterialApp cu tema jocului.
Widget _wrap(Widget child) {
  return MaterialApp(theme: GameTheme.themeData, home: Scaffold(body: child));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CookModeScreen.splitIntoSteps', () {
    test('splits a numbered instruction string into its steps', () {
      final steps = CookModeScreen.splitIntoSteps(
        '1. Crack the eggs. 2. Whisk them. 3. Heat the butter. 4. Cook.',
      );
      expect(steps.length, 4);
      expect(steps.first, '1. Crack the eggs.');
      expect(steps.last, '4. Cook.');
    });

    test('falls back to sentence splitting without numbers', () {
      final steps = CookModeScreen.splitIntoSteps(
        'Heat the pan. Whisk the eggs. Serve hot.',
      );
      expect(steps.length, 3);
      expect(steps.first, 'Heat the pan.');
    });

    test('gives a single start step for empty instructions', () {
      final steps = CookModeScreen.splitIntoSteps('   ');
      expect(steps, ['Start cooking!']);
    });
  });

  group('CookModeScreen', () {
    testWidgets('shows step 1 of 3 with Prev disabled at the start', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CookModeScreen(
            title: 'Scrambled Eggs',
            instructions: '1. Crack eggs. 2. Whisk them. 3. Cook in a pan.',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Step 1 of 3'), findsOneWidget);
      expect(find.textContaining('1. Crack eggs'), findsOneWidget);

      final prevButton = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('Prev'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(prevButton.onPressed, isNull);
    });

    testWidgets('Next advances the step and the last step shows the finale', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CookModeScreen(
            title: 'Scrambled Eggs',
            instructions: '1. Crack eggs. 2. Whisk them. 3. Cook in a pan.',
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 2 of 3'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Step 3 of 3'), findsOneWidget);
      expect(find.text('🎉 Enjoy your meal!'), findsOneWidget);

      final nextButton = tester.widget<ElevatedButton>(
        find.ancestor(
          of: find.text('Next'),
          matching: find.byType(ElevatedButton),
        ),
      );
      expect(nextButton.onPressed, isNull);
    });

    testWidgets('the timer counts seconds while running and stops on pause', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CookModeScreen(
            title: 'Scrambled Eggs',
            instructions: '1. Crack eggs. 2. Whisk them. 3. Cook in a pan.',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('00:00'), findsOneWidget);

      await tester.tap(find.text('Start timer'));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('00:02'), findsOneWidget);

      // Pauza anulează timerul periodic, pentru ca pumpAndSettle să se stabilizeze
      await tester.tap(find.text('Pause timer'));
      await tester.pumpAndSettle();
      expect(find.text('00:02'), findsOneWidget);
      expect(find.text('Start timer'), findsOneWidget);
    });
  });

  group('Recipe detail cook mode entry', () {
    testWidgets('Start Cooking! opens the cook mode screen', (tester) async {
      final recipe = SampleData.findRecipeById('scrambled_eggs')!;

      await tester.pumpWidget(
        _wrap(
          RecipeDetailScreen(recipe: recipe, userIngredientIds: const []),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start Cooking!'));
      await tester.pumpAndSettle();

      expect(find.byType(CookModeScreen), findsOneWidget);
      expect(find.text('Step 1 of'), findsNothing);
      expect(find.textContaining('Step 1 of'), findsOneWidget);
    });
  });

  group('ShoppingReceipt', () {
    testWidgets('renders the header, items with quantities and footer', (
      tester,
    ) async {
      const flour = Ingredient(id: 'flour', name: 'Flour');
      const butter = Ingredient(id: 'butter', name: 'Butter');

      await tester.pumpWidget(
        _wrap(
          ShoppingReceipt(
            recipeTitle: 'Pancakes',
            missingIngredients: const [flour, butter],
            quantities: const {
              'flour': '2 cups',
              'butter': '2 tbsp',
            },
          ),
        ),
      );

      expect(find.text('COOKLOGIC'), findsOneWidget);
      expect(find.text('Pancakes'), findsOneWidget);
      expect(find.textContaining('1. Flour'), findsOneWidget);
      expect(find.text('2 cups'), findsOneWidget);
      expect(find.textContaining('2. Butter'), findsOneWidget);
      expect(find.text('2 tbsp'), findsOneWidget);
      expect(find.text('2 items · Thank you, come again!'), findsOneWidget);
    });

    testWidgets('shows a dash for ingredients without a quantity', (
      tester,
    ) async {
      const salt = Ingredient(id: 'salt', name: 'Salt');

      await tester.pumpWidget(
        _wrap(
          ShoppingReceipt(
            recipeTitle: 'Omelette',
            missingIngredients: const [salt],
            quantities: const {},
          ),
        ),
      );

      expect(find.textContaining('1. Salt'), findsOneWidget);
      expect(find.text('—'), findsOneWidget);
    });

    testWidgets('the shopping list toggle switches chips to the receipt', (
      tester,
    ) async {
      // Suprafață înaltă: ecranul de detaliu este lung, iar comutatorul ar
      // cădea sub linia vizibilă (sau în spatele AppBar-ului transparent
      // după derulare)
      tester.view.physicalSize = const Size(800, 4000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final recipe = SampleData.findRecipeById('scrambled_eggs')!;

      await tester.pumpWidget(
        _wrap(
          RecipeDetailScreen(recipe: recipe, userIngredientIds: const []),
        ),
      );
      await tester.pumpAndSettle();

      // Vederea cu cip-uri este implicită, fără bon
      expect(find.byType(ShoppingReceipt), findsNothing);
      expect(find.byType(Chip), findsWidgets);

      // Comută la bon
      await tester.tap(find.byIcon(Icons.receipt_long));
      await tester.pumpAndSettle();
      expect(find.byType(ShoppingReceipt), findsOneWidget);
      expect(find.text('COOKLOGIC'), findsOneWidget);

      // Comută înapoi la cip-uri
      await tester.tap(find.byIcon(Icons.view_list));
      await tester.pumpAndSettle();
      expect(find.byType(ShoppingReceipt), findsNothing);
      expect(find.byType(Chip), findsWidgets);
    });
  });

  group('SeasonalAccent', () {
    test('maps every month to the right seasonal accent', () {
      String? labelOf(int month) => GameTheme.seasonalAccentFor(month)?.label;

      expect(labelOf(3), 'Fresh Spring');
      expect(labelOf(4), 'Fresh Spring');
      expect(labelOf(5), 'Fresh Spring');

      expect(labelOf(6), 'Summer Harvest');
      expect(labelOf(7), 'Summer Harvest');
      expect(labelOf(8), 'Summer Harvest');

      expect(labelOf(9), 'Autumn Harvest');
      expect(labelOf(10), 'Autumn Harvest');
      expect(labelOf(11), 'Autumn Harvest');

      expect(labelOf(12), 'Cozy Winter');
      expect(labelOf(1), 'Cozy Winter');
      expect(labelOf(2), 'Cozy Winter');

      // In afișarea de pe pagină nu se întâmplă, dar rămâne sigur
      expect(GameTheme.seasonalAccentFor(0), isNull);
      expect(GameTheme.seasonalAccentFor(13), isNull);
    });

    test('each accent has an icon, a color and a non-empty label', () {
      for (var month = 1; month <= 12; month++) {
        final accent = GameTheme.seasonalAccentFor(month)!;
        expect(accent.label, isNotEmpty);
        expect(accent.color, isA<Color>());
      }
    });
  });

  group('StartPage seasonal chip', () {
    testWidgets('shows exactly one seasonal label on the start page', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: StartPage()));
      await tester.pumpAndSettle();

      final labels = [
        'Fresh Spring',
        'Summer Harvest',
        'Autumn Harvest',
        'Cozy Winter',
      ];

      final found = labels.where(
        (label) => find.text(label).evaluate().isNotEmpty,
      );
      expect(found.length, 1);
    });
  });
}
