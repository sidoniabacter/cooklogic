// Teste widget pentru frigiderul vizual, magneții săi și filtrul use-it-up.
//
// Frigiderul este o oglindă live a selecției de ingrediente: ingredientele
// selectate apar ca obiecte pe rafturile desenate, atingerea unui obiect îl
// scoate din selecție, iar apăsarea lungă pornește filtrul "cook with this"
// de pe ecranul rețetelor.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/screens/ingredients_screen.dart';
import 'package:flutter_application_cooklogic/screens/recipes_screen.dart';
import 'package:flutter_application_cooklogic/theme/game_theme.dart';
import 'package:flutter_application_cooklogic/utils/game_state.dart';
import 'package:flutter_application_cooklogic/utils/recipe_matcher.dart';
import 'package:flutter_application_cooklogic/widgets/visual_fridge.dart';

/// Înfășoară [child] într-un MaterialApp cu tema jocului.
Widget _wrap(Widget child) {
  return MaterialApp(theme: GameTheme.themeData, home: Scaffold(body: child));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GameState.reset();
  });

  group('VisualFridge', () {
    testWidgets('shows the empty state when nothing is selected', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          VisualFridge(
            selectedIngredientIds: const [],
            onIngredientRemoved: (_) {},
            onCookWithIngredient: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your fridge is hungry'), findsOneWidget);
      expect(find.text('Add ingredients below to fill it'), findsOneWidget);
    });

    testWidgets('mirrors the selection as items on the shelves', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          VisualFridge(
            selectedIngredientIds: const ['tomato', 'egg'],
            onIngredientRemoved: (_) {},
            onCookWithIngredient: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final fridge = find.byType(VisualFridge);
      expect(find.descendant(of: fridge, matching: find.text('Tomato')), findsOneWidget);
      expect(find.descendant(of: fridge, matching: find.text('Egg')), findsOneWidget);
      expect(find.descendant(of: fridge, matching: find.text('🍅')), findsOneWidget);
      expect(find.text('Your fridge is hungry'), findsNothing);
    });

    testWidgets('tapping an item reports it for removal', (tester) async {
      String? removed;
      await tester.pumpWidget(
        _wrap(
          VisualFridge(
            selectedIngredientIds: const ['tomato'],
            onIngredientRemoved: (id) => removed = id,
            onCookWithIngredient: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(of: find.byType(VisualFridge), matching: find.text('Tomato')),
      );

      expect(removed, 'tomato');
    });

    testWidgets('long-pressing an item starts the cook-with filter', (
      tester,
    ) async {
      String? cookWith;
      await tester.pumpWidget(
        _wrap(
          VisualFridge(
            selectedIngredientIds: const ['tomato'],
            onIngredientRemoved: (_) {},
            onCookWithIngredient: (id) => cookWith = id,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.longPress(
        find.descendant(of: find.byType(VisualFridge), matching: find.text('Tomato')),
      );

      expect(cookWith, 'tomato');
    });

    testWidgets('shows an overflow note beyond the visible slots', (
      tester,
    ) async {
      final manyIds = List<String>.generate(20, (i) => 'ingredient_$i');
      await tester.pumpWidget(
        _wrap(
          VisualFridge(
            selectedIngredientIds: manyIds,
            onIngredientRemoved: (_) {},
            onCookWithIngredient: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 3 rafturi x 6 locuri = 18 vizibile, deci 2 rămân ca notă de numărare
      expect(find.text('+2 more in the fridge'), findsOneWidget);
    });

    testWidgets('unlocked achievements appear as magnets on the door', (
      tester,
    ) async {
      GameState.completeRecipe(
        recipeId: 'scrambled_eggs',
        difficulty: 1.0,
        ingredientCount: 4,
        prepTimeMinutes: 10,
        category: 'breakfast',
        isPerfectMatch: false,
      );

      await tester.pumpWidget(
        _wrap(
          VisualFridge(
            selectedIngredientIds: const [],
            onIngredientRemoved: (_) {},
            onCookWithIngredient: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(GameState.unlockedAchievements, isNotEmpty);
      expect(find.byTooltip('First Recipe Found'), findsOneWidget);
    });
  });

  group('VisualFridge inside IngredientsScreen', () {
    testWidgets('tapping the fridge item deselects the ingredient', (
      tester,
    ) async {
      List<String>? latestSelection;
      await tester.pumpWidget(
        _wrap(
          IngredientsScreen(
            selectedIngredientIds: const ['tomato'],
            onIngredientsChanged: (ids) => latestSelection = ids,
            onCookWithIngredient: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(of: find.byType(VisualFridge), matching: find.text('Tomato')),
      );
      // Consumă timerul de 500 ms al animației de selecție din ecran
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      expect(latestSelection, isNotNull);
      expect(latestSelection, isNot(contains('tomato')));
    });

    testWidgets('long-pressing the fridge item requests the cook filter', (
      tester,
    ) async {
      String? cookWith;
      await tester.pumpWidget(
        _wrap(
          IngredientsScreen(
            selectedIngredientIds: const ['tomato'],
            onIngredientsChanged: (_) {},
            onCookWithIngredient: (id) => cookWith = id,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.longPress(
        find.descendant(of: find.byType(VisualFridge), matching: find.text('Tomato')),
      );

      expect(cookWith, 'tomato');
    });
  });

  group('RecipesScreen use-it-up filter', () {
    /// Pompă RecipesScreen cu filtrul use-it-up configurat.
    Future<void> pumpRecipes(
      WidgetTester tester, {
      required String? useItUpIngredientId,
      required VoidCallback? onCleared,
    }) async {
      await tester.pumpWidget(
        _wrap(
          RecipesScreen(
            selectedIngredientIds: const ['egg', 'butter', 'salt', 'pepper'],
            useItUpIngredientId: useItUpIngredientId,
            onUseItUpCleared: onCleared,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the banner and only recipes using the ingredient', (
      tester,
    ) async {
      // Suprafață înaltă: lista leneșă trebuie să construiască toate
      // cardurile pentru aserțiunile de mai jos
      await tester.binding.setSurfaceSize(const Size(800, 4000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await pumpRecipes(
        tester,
        useItUpIngredientId: 'egg',
        onCleared: () {},
      );

      expect(find.text('🍳 Cooking with: Egg'), findsOneWidget);

      final scores = RecipeMatcher.calculateMatchPercentages(
        allRecipes: SampleData.recipes,
        userIngredientIds: const ['egg', 'butter', 'salt', 'pepper'],
      );
      final matching = RecipeMatcher.findMatchingRecipesFromScores(
        scores,
        minMatchThreshold: 0.5,
      );
      final expected = matching
          .where((recipe) => recipe.requiredIngredientIds.contains('egg'))
          .toList();
      final filtered = matching
          .where((recipe) => !recipe.requiredIngredientIds.contains('egg'))
          .toList();

      expect(expected, isNotEmpty);
      for (final recipe in expected) {
        expect(find.text(recipe.title), findsOneWidget);
      }
      for (final recipe in filtered) {
        expect(find.text(recipe.title), findsNothing);
      }
    });

    testWidgets('the banner close button clears the filter', (tester) async {
      var cleared = false;
      await pumpRecipes(
        tester,
        useItUpIngredientId: 'egg',
        onCleared: () => cleared = true,
      );

      await tester.tap(find.byTooltip('Clear filter'));

      expect(cleared, isTrue);
    });

    testWidgets('no banner when the filter is inactive', (tester) async {
      await pumpRecipes(tester, useItUpIngredientId: null, onCleared: null);

      expect(find.text('🍳 Cooking with: Egg'), findsNothing);
    });
  });
}
