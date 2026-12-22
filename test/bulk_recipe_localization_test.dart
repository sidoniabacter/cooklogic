import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/models/recipe.dart';
import 'package:flutter_application_cooklogic/utils/app_localization.dart';
import 'package:flutter_application_cooklogic/utils/content_localization.dart';
import 'package:flutter_application_cooklogic/utils/my_memory_translation.dart';

const _bulkRecipe = Recipe(
  id: 'bulk_test',
  title: 'Quick Bowl breakfast',
  description: 'A breakfast recipe made with egg, milk and more.',
  requiredIngredientIds: <String>['egg', 'milk'],
  instructions: '1. Prepare the ingredients. 2. Cook until done. 3. Season to taste. 4. Serve.',
);

void main() {
  setUp(() async {
    MyMemoryTranslation.resetForTesting();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppLocalization.load();
    await AppLocalization.setLocale(romanianLocale);
  });

  tearDown(() async {
    MyMemoryTranslation.resetForTesting();
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppLocalization.load();
  });

  // Verifică traducerea conținutului bulk și păstrarea datelor canonice.
  test('translates bulk recipe content without changing canonical data', () {
    expect(trRecipeTitle(_bulkRecipe), 'bol (mic dejun) - Rapid');
    expect(
      trRecipeDescription(_bulkRecipe),
      'O rețetă de mic dejun realizată cu Ou, Lapte și altele.',
    );
    expect(
      trRecipeInstructions(_bulkRecipe),
      '1. Prepară ingredientele. 2. Gătește până când sunt gata. 3. Condimentează după gust. 4. Servește.',
    );

    expect(_bulkRecipe.title, 'Quick Bowl breakfast');
    expect(
      _bulkRecipe.description,
      'A breakfast recipe made with egg, milk and more.',
    );
    expect(
      _bulkRecipe.instructions,
      '1. Prepare the ingredients. 2. Cook until done. 3. Season to taste. 4. Serve.',
    );
  });

  // Acoperă toate rețetele generate, nu doar un exemplu izolat.
  test('covers every generated bulk recipe with Romanian content', () {
    final untranslated = <String>[];
    for (final recipe in SampleData.recipes) {
      if (!recipe.id.startsWith('bulk_')) continue;
      if (trRecipeTitle(recipe) == recipe.title ||
          trRecipeDescription(recipe) == recipe.description ||
          trRecipeInstructions(recipe) == recipe.instructions) {
        untranslated.add(recipe.id);
      }
    }

    expect(untranslated, isEmpty);
  });

  // Textul necunoscut rămâne vizibil în engleză, fără traducere parțială.
  test('keeps unmapped bulk content in English', () {
    const recipe = Recipe(
      id: 'bulk_unmapped',
      title: 'Unknown Bowl breakfast',
      description: 'Unknown description',
      requiredIngredientIds: <String>[],
      instructions: 'Unknown instructions',
    );

    expect(trRecipeTitle(recipe), recipe.title);
    expect(trRecipeDescription(recipe), recipe.description);
    expect(trRecipeInstructions(recipe), recipe.instructions);
  });

  // Verifică păstrarea textului englezesc când limba selectată este engleza.
  test('keeps bulk content in English when English is selected', () async {
    await AppLocalization.setLocale(englishLocale);

    expect(trRecipeTitle(_bulkRecipe), _bulkRecipe.title);
    expect(trRecipeDescription(_bulkRecipe), _bulkRecipe.description);
    expect(trRecipeInstructions(_bulkRecipe), _bulkRecipe.instructions);
  });

  // Cantitățile bulk folosesc regulile existente pentru unități.
  test('translates bulk quantity units', () {
    expect(trQuantity('1 cup'), '1 cană');
    expect(trQuantity('2 pieces'), '2 bucăți');
    expect(trQuantity('to taste'), 'după gust');
  });

  // Localizarea bulk nu trebuie să trimită cereri către MyMemory.
  test('does not request MyMemory for bulk content', () async {
    var requestCount = 0;
    MyMemoryTranslation.setClientForTesting(
      MockClient((request) async {
        requestCount++;
        return http.Response('{}', 200);
      }),
    );

    trRecipeTitle(_bulkRecipe);
    trRecipeDescription(_bulkRecipe);
    trRecipeInstructions(_bulkRecipe);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(requestCount, 0);
  });
}
