import '../data/sample_data.dart';
import '../models/ingredient.dart';
import '../models/recipe.dart';
import 'app_localization.dart';

/// Traduc textul ingredientului integrat și textul ingredientului adăugat de utilizator.
String trIngredientContent(Ingredient ingredient, String content) {
  return SampleData.isBuiltInIngredient(ingredient.id) ? tr(content) : trCustomContent(content);
}

/// Traduc textul rețetei integrate și textul rețetei adăugate de utilizator.
String trRecipeContent(Recipe recipe, String content) {
  return SampleData.isBuiltInRecipe(recipe.id) ? tr(content) : trCustomContent(content);
}

/// Întoarce numele localizat al ingredientului.
String trIngredientName(Ingredient ingredient) => trIngredientContent(ingredient, ingredient.name);

/// Întoarce titlul localizat al rețetei.
String trRecipeTitle(Recipe recipe) => trRecipeContent(recipe, recipe.title);

/// Întoarce descrierea localizată a rețetei.
String trRecipeDescription(Recipe recipe) => trRecipeContent(recipe, recipe.description);

/// Întoarce instrucțiunile localizate ale rețetei.
String trRecipeInstructions(Recipe recipe) => trRecipeContent(recipe, recipe.instructions);
