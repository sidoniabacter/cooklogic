import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/models/ingredient.dart';
import 'package:flutter_application_cooklogic/models/recipe.dart';
import 'package:flutter_application_cooklogic/utils/recipe_storage.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  /// Creează o rețetă de test cu [id]-ul dat.
  Recipe buildRecipe({String id = 'r1'}) {
    return Recipe(
      id: id,
      title: 'Greek Cucumber Salad',
      description: 'A fresh salad with feta and lemon dressing.',
      requiredIngredientIds: const ['cucumber', 'tomato', 'feta'],
      instructions: 'Slice, crumble, whisk, toss.',
      prepTimeMinutes: 15,
      servings: 4,
      category: 'lunch',
      difficulty: 1.0,
    );
  }

  group('RecipeStorage recipe persistence', () {
    test('loadRecipes with empty storage returns an empty list', () async {
      final recipes = await RecipeStorage.loadRecipes();

      expect(recipes, isEmpty);
    });

    test('saveRecipe then loadRecipes round-trips all fields', () async {
      final recipe = buildRecipe();

      await RecipeStorage.saveRecipe(recipe);
      final loaded = await RecipeStorage.loadRecipes();

      expect(loaded.length, 1);
      expect(loaded.first.id, 'r1');
      expect(loaded.first.title, 'Greek Cucumber Salad');
      expect(loaded.first.requiredIngredientIds, ['cucumber', 'tomato', 'feta']);
      expect(loaded.first.prepTimeMinutes, 15);
      expect(loaded.first.servings, 4);
      expect(loaded.first.category, 'lunch');
      expect(loaded.first.difficulty, 1.0);
    });

    test('saveRecipe with the same ID twice does not duplicate', () async {
      await RecipeStorage.saveRecipe(buildRecipe(id: 'r1'));
      await RecipeStorage.saveRecipe(
        buildRecipe(id: 'r1').copyWith(title: 'Renamed Salad'),
      );

      final loaded = await RecipeStorage.loadRecipes();

      expect(loaded.length, 1);
      expect(loaded.first.title, 'Renamed Salad');
    });

    test('two recipes with different IDs are both saved', () async {
      await RecipeStorage.saveRecipe(buildRecipe(id: 'r1'));
      await RecipeStorage.saveRecipe(buildRecipe(id: 'r2'));

      final loaded = await RecipeStorage.loadRecipes();

      expect(loaded.length, 2);
      expect(loaded.map((r) => r.id), containsAll(['r1', 'r2']));
    });
  });

  group('RecipeStorage ingredient persistence', () {
    test('loadIngredients with empty storage returns an empty list',
        () async {
      final ingredients = await RecipeStorage.loadIngredients();

      expect(ingredients, isEmpty);
    });

    test('saveIngredient then loadIngredients round-trips the fields',
        () async {
      const cucumber = Ingredient(
        id: 'ing_123',
        name: 'Cucumber',
        category: 'vegetables',
      );

      await RecipeStorage.saveIngredient(cucumber);
      final loaded = await RecipeStorage.loadIngredients();

      expect(loaded.length, 1);
      expect(loaded.first.id, 'ing_123');
      expect(loaded.first.name, 'Cucumber');
      expect(loaded.first.category, 'vegetables');
    });

    test('saveIngredient with the same ID twice does not duplicate',
        () async {
      const cucumber = Ingredient(
        id: 'ing_123',
        name: 'Cucumber',
        category: 'vegetables',
      );

      await RecipeStorage.saveIngredient(cucumber);
      await RecipeStorage.saveIngredient(cucumber);

      final loaded = await RecipeStorage.loadIngredients();

      expect(loaded.length, 1);
    });
  });
}
