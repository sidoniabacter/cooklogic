import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';

/// Serviciu pentru persistarea rețetelor adăugate de utilizatori și a
/// ingredientelor create automat odată cu ele.
///
/// `SampleData` pornește de la o listă fixă în memorie, astfel că orice lucru
/// adaugă un utilizator prin ecranul Add Recipe s-ar pierde la repornirea
/// aplicației. Clasa păstrează aceste contribuții în SharedPreferences și este
/// recitită la pornire (vezi IngredientsPage.initState din main.dart).
class RecipeStorage {
  static const String _contributedRecipesKey = 'contributed_recipes';
  static const String _contributedIngredientsKey = 'contributed_ingredients';

  /// Încarcă toate rețetele contribuite din stocare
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

  /// Adaugă o rețetă contribuita în stocare, înlocuind orice rețetă cu
  /// același ID
  static Future<void> saveRecipe(Recipe recipe) async {
    final prefs = await SharedPreferences.getInstance();
    final recipes = prefs.getStringList(_contributedRecipesKey) ?? [];
    final recipeJson = jsonEncode(recipe.toJson());

    // Înlocuiește o intrare existentă cu același ID, altfel adaugă la final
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

  /// Încarcă toate ingredientele contribuite din stocare
  static Future<List<Ingredient>> loadIngredients() async {
    final prefs = await SharedPreferences.getInstance();
    final ingredientsJson = prefs.getStringList(_contributedIngredientsKey) ?? [];
    return ingredientsJson
        .map(
          (json) => Ingredient.fromJson(
            jsonDecode(json) as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  /// Adaugă un ingredient contribuita în stocare, sărind peste cel care este
  /// deja stocat (ingredientele au ID-uri unice și nume normalizate unice)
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
