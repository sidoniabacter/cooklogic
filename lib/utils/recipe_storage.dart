import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';

/// Service for persisting user-contributed recipes and the ingredients
/// that were automatically created along with them.
///
/// `SampleData` starts from a fixed in-memory list, so anything a user adds
/// through the Add Recipe screen would be lost on an app restart. This class
/// keeps those contributions in SharedPreferences and is read back at
/// startup (see IngredientsPage.initState in main.dart).
class RecipeStorage {
  static const String _contributedRecipesKey = 'contributed_recipes';
  static const String _contributedIngredientsKey = 'contributed_ingredients';

  /// Loads all contributed recipes from storage
  static Future<List<Recipe>> loadRecipes() async {
    final prefs = await SharedPreferences.getInstance();
    final recipesJson = prefs.getStringList(_contributedRecipesKey) ?? [];
    return recipesJson
        .map(
          (json) => Recipe.fromJson(
            jsonDecode(json) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  /// Adds a contributed recipe to storage, replacing any recipe with the
  /// same ID
  static Future<void> saveRecipe(Recipe recipe) async {
    final prefs = await SharedPreferences.getInstance();
    final recipes = prefs.getStringList(_contributedRecipesKey) ?? [];
    final recipeJson = jsonEncode(recipe.toJson());

    // Replace an existing entry with the same ID, otherwise append
    final existingIndex = recipes.indexWhere((json) {
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      return decoded['id'] == recipe.id;
    });
    if (existingIndex >= 0) {
      recipes[existingIndex] = recipeJson;
    } else {
      recipes.add(recipeJson);
    }

    await prefs.setStringList(_contributedRecipesKey, recipes);
  }

  /// Loads all contributed ingredients from storage
  static Future<List<Ingredient>> loadIngredients() async {
    final prefs = await SharedPreferences.getInstance();
    final ingredientsJson =
        prefs.getStringList(_contributedIngredientsKey) ?? [];
    return ingredientsJson
        .map(
          (json) => Ingredient.fromJson(
            jsonDecode(json) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  /// Adds a contributed ingredient to storage, skipping one that is already
  /// stored (ingredients have unique IDs and unique normalized names)
  static Future<void> saveIngredient(Ingredient ingredient) async {
    final prefs = await SharedPreferences.getInstance();
    final ingredients = prefs.getStringList(_contributedIngredientsKey) ?? [];

    final alreadyStored = ingredients.any((json) {
      final decoded = jsonDecode(json) as Map<String, dynamic>;
      return decoded['id'] == ingredient.id;
    });
    if (alreadyStored) return;

    ingredients.add(jsonEncode(ingredient.toJson()));
    await prefs.setStringList(_contributedIngredientsKey, ingredients);
  }
}
