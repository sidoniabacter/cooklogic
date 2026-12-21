import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/models/ingredient.dart';
import 'package:flutter_application_cooklogic/models/recipe.dart';
import 'package:flutter_application_cooklogic/screens/start_page.dart';
import 'package:flutter_application_cooklogic/utils/app_localization.dart';
import 'package:flutter_application_cooklogic/utils/content_localization.dart';
import 'package:flutter_application_cooklogic/utils/my_memory_translation.dart';

void main() {
  setUp(() async {
    MyMemoryTranslation.resetForTesting();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppLocalization.load();
  });

  tearDown(() async {
    MyMemoryTranslation.resetForTesting();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppLocalization.load();
  });

  test('defaults to English when no language is saved', () {
    expect(AppLocalization.locale, englishLocale);
    expect(tr('PLAY NOW'), 'PLAY NOW');
  });

  test('falls back to English for an invalid saved language', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'cooklogic_language': 'unsupported',
    });

    await AppLocalization.load();

    expect(AppLocalization.locale, englishLocale);
  });

  test('loads Romanian and substitutes placeholders', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'cooklogic_language': romanianLocale,
    });

    await AppLocalization.load();

    expect(AppLocalization.locale, romanianLocale);
    expect(
      tr('Discover Recipes ({count})', <String, Object?>{'count': 3}),
      'Descoperă rețetele (3)',
    );
  });

  test('setLocale persists the choice and notifies listeners', () async {
    var notifications = 0;
    void listener() => notifications++;
    AppLocalization.localeNotifier.addListener(listener);
    addTearDown(() => AppLocalization.localeNotifier.removeListener(listener));

    await AppLocalization.setLocale(romanianLocale);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('cooklogic_language'), romanianLocale);
    expect(AppLocalization.locale, romanianLocale);
    expect(notifications, greaterThan(0));

    await AppLocalization.load();
    expect(AppLocalization.locale, romanianLocale);
  });

  test('rejects unsupported languages', () async {
    await expectLater(
      AppLocalization.setLocale('unsupported'),
      throwsArgumentError,
    );
  });

  test('translates built-in content and quantity units', () async {
    await AppLocalization.setLocale(romanianLocale);

    expect(tr('Egg'), 'Ou');
    expect(tr('Scrambled Eggs'), 'Ouă amestecate');
    expect(tr('breakfast'), 'Mic dejun');
    expect(trQuantity('4 pieces'), '4 bucăți');
    expect(trQuantity('2 tbsp'), '2 lingură');
    expect(trQuantity('to taste'), 'după gust');
  });

  test('known quantity units avoid background requests', () async {
    var requests = 0;
    MyMemoryTranslation.setClientForTesting(
      MockClient((request) async {
        requests++;
        return http.Response('{}', 200);
      }),
    );
    await AppLocalization.setLocale(romanianLocale);

    expect(trQuantity('4 pieces'), '4 bucăți');
    expect(trQuantity('2 ml'), '2 ml');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(requests, 0);
  });

  test('translates built-in and custom content with background fallback', () async {
    final translations = <String, String>{
      'My custom recipe': 'Rețeta mea personalizată',
      'Custom description': 'Descriere personalizată',
      'Custom instructions': 'Instrucțiuni personalizate',
      'Custom ingredient': 'Ingredient personalizat',
    };
    MyMemoryTranslation.setClientForTesting(
      MockClient((request) async {
        final source = request.url.queryParameters['q']!;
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

    const customRecipe = Recipe(
      id: 'custom-recipe',
      title: 'My custom recipe',
      description: 'Custom description',
      requiredIngredientIds: <String>[],
      instructions: 'Custom instructions',
    );
    SampleData.addRecipe(customRecipe);
    addTearDown(() => SampleData.removeRecipe(customRecipe.id));
    const customIngredient = Ingredient(
      id: 'custom-ingredient',
      name: 'Custom ingredient',
    );
    final builtInRecipe = SampleData.findRecipeById('scrambled_eggs')!;

    expect(SampleData.isBuiltInRecipe(customRecipe.id), isFalse);
    expect(trRecipeTitle(builtInRecipe), 'Ouă amestecate');
    expect(trRecipeTitle(customRecipe), 'My custom recipe');
    expect(trRecipeDescription(customRecipe), 'Custom description');
    expect(trRecipeInstructions(customRecipe), 'Custom instructions');
    expect(trIngredientName(customIngredient), 'Custom ingredient');

    await waitForTranslation(() {
      return trRecipeTitle(customRecipe) == 'Rețeta mea personalizată' &&
          trRecipeDescription(customRecipe) == 'Descriere personalizată' &&
          trRecipeInstructions(customRecipe) == 'Instrucțiuni personalizate' &&
          trIngredientName(customIngredient) == 'Ingredient personalizat';
    });

    expect(trRecipeTitle(customRecipe), 'Rețeta mea personalizată');
    expect(trRecipeDescription(customRecipe), 'Descriere personalizată');
    expect(trRecipeInstructions(customRecipe), 'Instrucțiuni personalizate');
    expect(trIngredientName(customIngredient), 'Ingredient personalizat');
    expect(customRecipe.title, 'My custom recipe');
    expect(customRecipe.description, 'Custom description');
    expect(customRecipe.instructions, 'Custom instructions');
    expect(customIngredient.name, 'Custom ingredient');
  });

  test('translates Romanian custom content for English without changing it', () async {
    final translations = <String, String>{
      'Rețeta mea': 'My recipe',
      'Descriere românească': 'Romanian description',
      'Instrucțiuni românești': 'Romanian instructions',
      'Ingredient românesc': 'Romanian ingredient',
    };
    MyMemoryTranslation.setClientForTesting(
      MockClient((request) async {
        expect(request.url.queryParameters['langpair'], 'ro|en');
        final source = request.url.queryParameters['q']!;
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
    await AppLocalization.setLocale(englishLocale);

    const recipe = Recipe(
      id: 'romanian-custom-recipe',
      title: 'Rețeta mea',
      description: 'Descriere românească',
      requiredIngredientIds: <String>[],
      instructions: 'Instrucțiuni românești',
    );
    const ingredient = Ingredient(
      id: 'romanian-custom-ingredient',
      name: 'Ingredient românesc',
    );

    expect(trRecipeTitle(recipe), 'Rețeta mea');
    expect(trIngredientName(ingredient), 'Ingredient românesc');
    await waitForTranslation(() {
      return trRecipeTitle(recipe) == 'My recipe' &&
          trRecipeDescription(recipe) == 'Romanian description' &&
          trRecipeInstructions(recipe) == 'Romanian instructions' &&
          trIngredientName(ingredient) == 'Romanian ingredient';
    });

    expect(trRecipeTitle(recipe), 'My recipe');
    expect(trRecipeDescription(recipe), 'Romanian description');
    expect(trRecipeInstructions(recipe), 'Romanian instructions');
    expect(trIngredientName(ingredient), 'Romanian ingredient');
    expect(recipe.title, 'Rețeta mea');
    expect(recipe.description, 'Descriere românească');
    expect(recipe.instructions, 'Instrucțiuni românești');
    expect(ingredient.name, 'Ingredient românesc');
  });

  testWidgets('selector changes the Start Page to Romanian', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: StartPage()));

    expect(find.text('PLAY NOW'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('RO'));
    await tester.pumpAndSettle();

    expect(AppLocalization.locale, romanianLocale);
    expect(find.text('JOACĂ ACUM'), findsOneWidget);
  });
}

/// Așteaptă până când [condition] devine adevărată (cu timeout).
Future<void> waitForTranslation(bool Function() condition) async {
  for (var attempt = 0; attempt < 200; attempt++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  throw StateError('Translation condition was not met within timeout');
}
