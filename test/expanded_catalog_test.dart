import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/utils/app_localization.dart';
import 'package:flutter_application_cooklogic/utils/ingredient_substitutes.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppLocalization.load();
  });

  final catalogRecipes = SampleData.recipes
      .where((recipe) => recipe.id.startsWith('catalog_'))
      .toList();
  final newIngredients = SampleData.ingredients
      .where((ingredient) => ingredient.id.startsWith('extra_'))
      .toList();

  test('exactly 100 new catalog recipes were added', () {
    expect(catalogRecipes, hasLength(100));
  });

  test('new catalog recipes have distinct titles', () {
    expect(catalogRecipes.map((recipe) => recipe.title).toSet(), hasLength(100));
  });

  test('recipe and ingredient IDs are unique', () {
    final recipeIds = SampleData.recipes.map((recipe) => recipe.id).toList();
    expect(recipeIds.toSet(), hasLength(recipeIds.length));

    final ingredientIds = SampleData.ingredients
        .map((ingredient) => ingredient.id)
        .toList();
    expect(ingredientIds.toSet(), hasLength(ingredientIds.length));
  });

  test('every recipe ingredient reference resolves to a known ingredient', () {
    for (final recipe in SampleData.recipes) {
      for (final id in recipe.requiredIngredientIds) {
        expect(
          SampleData.findIngredientById(id),
          isNotNull,
          reason: '${recipe.id} references unknown ingredient $id',
        );
      }
    }
  });

  test('catalog recipe quantities only reference their own ingredients', () {
    for (final recipe in catalogRecipes) {
      for (final id in recipe.ingredientQuantities.keys) {
        expect(
          recipe.requiredIngredientIds,
          contains(id),
          reason: '${recipe.id} has a quantity for $id but does not require it',
        );
      }
    }
  });

  test('substitutions only reference existing ingredient IDs', () {
    final knownIds = SampleData.ingredients
        .map((ingredient) => ingredient.id)
        .toSet();
    for (final recipe in SampleData.recipes) {
      for (final id in recipe.requiredIngredientIds) {
        final substitutes = IngredientSubstitutes.getSubstitutes(id);
        for (final substitute in substitutes) {
          expect(
            knownIds.contains(substitute),
            isTrue,
            reason: '$id lists unknown substitute $substitute',
          );
        }
        expect(
          IngredientSubstitutes.getSubstituteIngredients(id),
          hasLength(substitutes.length),
          reason: '$id has substitutes that do not resolve to ingredients',
        );
      }
    }
  });

  test('sour cream can be replaced with Greek yogurt', () {
    expect(
      IngredientSubstitutes.getSubstitutes('sour_cream'),
      contains('extra_greek_yogurt'),
    );
    expect(SampleData.findIngredientById('extra_greek_yogurt'), isNotNull);
  });

  test('new built-in content is registered in the built-in ID sets', () {
    for (final recipe in catalogRecipes) {
      expect(
        SampleData.isBuiltInRecipe(recipe.id),
        isTrue,
        reason: '${recipe.id} is missing from _builtInRecipeIds',
      );
    }
    for (final ingredient in newIngredients) {
      expect(
        SampleData.isBuiltInIngredient(ingredient.id),
        isTrue,
        reason: '${ingredient.id} is missing from _builtInIngredientIds',
      );
    }
  });

  test('Romanian dictionary covers every new ingredient name', () {
    for (final ingredient in newIngredients) {
      expect(
        AppLocalization.hasDictionaryEntry(ingredient.name),
        isTrue,
        reason: 'Missing Romanian translation for ${ingredient.name}',
      );
    }
  });

  test('Romanian dictionary covers every new recipe title, description and instructions', () {
    for (final recipe in catalogRecipes) {
      for (final content in <String>[
        recipe.title,
        recipe.description,
        recipe.instructions,
      ]) {
        expect(
          AppLocalization.hasDictionaryEntry(content),
          isTrue,
          reason: 'Missing Romanian translation for ${recipe.id}: $content',
        );
      }
    }
  });

  test('Romanian locale returns translated new content', () async {
    await AppLocalization.setLocale(romanianLocale);
    addTearDown(() => AppLocalization.setLocale(englishLocale));

    expect(AppLocalization.translateDictionary('Greek Yogurt'), 'Iaurt grecesc');
    expect(
      AppLocalization.translateDictionary('Blueberry Pancakes'),
      'Clătite americane cu afine',
    );
  });
}
