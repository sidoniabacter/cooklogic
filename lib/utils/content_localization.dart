import '../data/sample_data.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import 'app_localization.dart';

/// Translates built-in ingredient text and user-added ingredient text.
String trIngredientContent(Ingredient ingredient, String content) {
  return SampleData.isBuiltInIngredient(ingredient.id) ? tr(content) : trCustomContent(content);
}

/// Translates built-in recipe text and user-added recipe text.
String trRecipeContent(Recipe recipe, String content) {
  return SampleData.isBuiltInRecipe(recipe.id) ? tr(content) : trCustomContent(content);
}

String trIngredientName(Ingredient ingredient) => trIngredientContent(ingredient, ingredient.name);

String trRecipeTitle(Recipe recipe) => trRecipeContent(recipe, recipe.title);

String trRecipeDescription(Recipe recipe) => trRecipeContent(recipe, recipe.description);

String trRecipeInstructions(Recipe recipe) => trRecipeContent(recipe, recipe.instructions);
