import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/models/recipe.dart';
import 'package:flutter_application_cooklogic/screens/cook_mode_screen.dart';
import 'package:flutter_application_cooklogic/screens/ingredients_screen.dart';
import 'package:flutter_application_cooklogic/screens/recipe_detail_screen.dart';
import 'package:flutter_application_cooklogic/screens/recipes_screen.dart';
import 'package:flutter_application_cooklogic/theme/game_theme.dart';
import 'package:flutter_application_cooklogic/utils/app_localization.dart';
import 'package:flutter_application_cooklogic/utils/game_state.dart';
import 'package:flutter_application_cooklogic/utils/my_memory_translation.dart';

/// Înfășoară [child] într-un MaterialApp cu tema jocului.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: GameTheme.themeData,
    home: Scaffold(body: child),
  );
}

void main() {
  setUp(() async {
    MyMemoryTranslation.resetForTesting();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    GameState.reset();
    await AppLocalization.load();
  });

  tearDown(() async {
    MyMemoryTranslation.resetForTesting();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppLocalization.load();
  });

  testWidgets('ingredient search matches the Romanian display name', (WidgetTester tester) async {
    await AppLocalization.setLocale(romanianLocale);
    await tester.pumpWidget(
      _wrap(
        IngredientsScreen(
          selectedIngredientIds: const <String>[],
          onIngredientsChanged: (_) {},
          onCookWithIngredient: (_) {},
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Roșie');
    await tester.pump();

    expect(find.text('Roșie'), findsWidgets);
    expect(find.text('Tomato'), findsNothing);
  });

  testWidgets('recipe search matches the Romanian display title', (WidgetTester tester) async {
    await AppLocalization.setLocale(romanianLocale);
    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _wrap(
        RecipesScreen(
          selectedIngredientIds: const <String>[
            'egg',
            'butter',
            'salt',
            'pepper',
          ],
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Ouă amestecate');
    await tester.pump();

    expect(find.text('Ouă amestecate'), findsWidgets);
    expect(find.text('Scrambled Eggs'), findsNothing);
  });

  testWidgets('recipe detail and cook mode render Romanian content', (WidgetTester tester) async {
    await AppLocalization.setLocale(romanianLocale);
    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final recipe = SampleData.findRecipeById('scrambled_eggs')!;

    await tester.pumpWidget(
      _wrap(
        RecipeDetailScreen(recipe: recipe, userIngredientIds: const <String>[]),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Ouă amestecate'), findsWidgets);
    expect(find.textContaining('Topește unt'), findsOneWidget);

    await tester.tap(find.text('Gătește acum!'));
    await tester.pumpAndSettle();

    expect(find.byType(CookModeScreen), findsOneWidget);
    expect(find.textContaining('1. Bate ouăle'), findsOneWidget);
  });

  testWidgets('open cook mode refreshes when the locale changes', (
    WidgetTester tester,
  ) async {
    final recipe = SampleData.findRecipeById('scrambled_eggs')!;
    await tester.pumpWidget(
      _wrap(
        CookModeScreen(
          title: recipe.title,
          instructions: recipe.instructions,
          recipe: recipe,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Scrambled Eggs'), findsOneWidget);
    expect(find.textContaining('1. Whisk eggs'), findsOneWidget);

    await AppLocalization.setLocale(romanianLocale);
    await tester.pumpAndSettle();

    expect(find.text('Ouă amestecate'), findsOneWidget);
    expect(find.textContaining('1. Bate ouăle'), findsOneWidget);

    await AppLocalization.setLocale(englishLocale);
    await tester.pumpAndSettle();

    expect(find.text('Scrambled Eggs'), findsOneWidget);
    expect(find.textContaining('1. Whisk eggs'), findsOneWidget);
  });

  testWidgets('custom recipe content refreshes after background translation', (
    WidgetTester tester,
  ) async {
    final translations = <String, String>{
      'Custom widget recipe': 'Rețeta personalizată pentru widget',
      'Custom widget description': 'Descriere personalizată pentru widget',
      'Custom widget instructions': 'Instrucțiuni personalizate pentru widget',
    };
    final releaseResponses = Completer<void>();
    addTearDown(() {
      if (!releaseResponses.isCompleted) releaseResponses.complete();
    });
    MyMemoryTranslation.setClientForTesting(
      MockClient((request) async {
        final source = request.url.queryParameters['q']!;
        await releaseResponses.future;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode(<String, Object?>{
              'responseStatus': 200,
              'responseData': <String, Object?>{
                'translatedText': translations[source] ?? source,
              },
            }),
          ),
          200,
        );
      }),
    );
    await AppLocalization.setLocale(romanianLocale);
    const recipe = Recipe(
      id: 'custom-widget-recipe',
      title: 'Custom widget recipe',
      description: 'Custom widget description',
      requiredIngredientIds: <String>[],
      instructions: 'Custom widget instructions',
    );

    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      _wrap(
        RecipeDetailScreen(recipe: recipe, userIngredientIds: const <String>[]),
      ),
    );
    await tester.pump();

    expect(find.text('Custom widget recipe'), findsWidgets);
    await tester.runAsync(() async {
      releaseResponses.complete();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    await pumpUntilTranslation(
      tester,
      () => find.text('Rețeta personalizată pentru widget').evaluate().isNotEmpty,
    );

    expect(find.text('Rețeta personalizată pentru widget'), findsWidgets);
    expect(find.text('Descriere personalizată pentru widget'), findsOneWidget);
    expect(find.text('Instrucțiuni personalizate pentru widget'), findsOneWidget);
    expect(recipe.title, 'Custom widget recipe');
    expect(recipe.instructions, 'Custom widget instructions');
  });

  testWidgets('substitutions replace ingredients in Romanian instructions', (
    WidgetTester tester,
  ) async {
    await AppLocalization.setLocale(romanianLocale);
    await tester.binding.setSurfaceSize(const Size(800, 4000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final recipe = SampleData.findRecipeById('scrambled_eggs')!;

    await tester.pumpWidget(
      _wrap(
        RecipeDetailScreen(
          recipe: recipe,
          userIngredientIds: const <String>['egg', 'salt', 'pepper'],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Margarină'));
    await tester.tap(find.text('Margarină'));
    await tester.pumpAndSettle();

    expect(find.textContaining('margarină'), findsWidgets);
    expect(find.textContaining('Topește unt'), findsNothing);
  });
}

/// Pompă cadre până când [condition] devine adevărată (cu timeout).
Future<void> pumpUntilTranslation(
  WidgetTester tester,
  bool Function() condition,
) async {
  for (var attempt = 0; attempt < 200; attempt++) {
    if (condition()) return;
    await tester.pump(const Duration(milliseconds: 10));
  }
  throw StateError('Translation widget condition was not met within timeout');
}
