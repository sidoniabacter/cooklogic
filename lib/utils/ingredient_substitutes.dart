import '../models/ingredient.dart';
import '../data/sample_data.dart';

/// Utility class for ingredient substitutions in CookLogic
///
/// Provides methods to find and work with ingredient substitutes,
/// allowing users to make recipes even when they're missing some ingredients.
class IngredientSubstitutes {
  /// Manual mapping of ingredient IDs to their substitutes
  /// Only includes RELEVANT, culinary-appropriate substitutions
  static const Map<String, List<String>> _substitutionMap = {
    // Dairy - realistic swaps
    'butter': ['margarine', 'olive_oil', 'vegetable_oil', 'ghee'],
    'milk': ['yogurt', 'cream', 'evaporated_milk'],
    'cheese': ['feta', 'mozzarella', 'cheddar'],
    'yogurt': ['milk', 'cream', 'sour_cream'],
    'cream': ['milk', 'yogurt', 'evaporated_milk'],
    
    // Meat - realistic swaps
    'chicken': ['turkey'],
    'beef': ['lamb'],
    'pork': ['chicken'],
    'bacon': ['pork', 'ham'],
    
    // Oils & fats
    'olive_oil': ['vegetable_oil', 'butter', 'sunflower_oil'],
    'vegetable_oil': ['olive_oil', 'sunflower_oil', 'butter'],
    'sunflower_oil': ['olive_oil', 'vegetable_oil'],
    
    // Flour & grains
    'flour': ['corn_starch'],
    'rice': ['quinoa', 'couscous'],
    'pasta': ['rice', 'quinoa'],
    
    // Vegetables
    'tomato': ['tomato_paste', 'tomato_sauce'],
    'onion': ['shallot', 'leek', 'garlic'],
    'garlic': ['onion', 'shallot', 'garlic_powder'],
    'potato': ['sweet_potato'],
    'carrot': ['parsnip'],
    'spinach': ['kale', 'swiss_chard'],
    'lettuce': ['spinach', 'cabbage'],
    'bell_pepper': ['tomato', 'zucchini'],
    
    // Fruits
    'apple': ['pear'],
    'banana': ['mango', 'apple'],
    'lemon': ['lime'],
    'orange': ['lemon', 'grapefruit'],
    
    // Sweeteners
    'sugar': ['honey', 'maple_syrup'],
    'honey': ['sugar', 'maple_syrup'],
    'maple_syrup': ['honey', 'sugar'],
    
    // Spices & herbs
    'paprika': ['cayenne', 'chili_powder'],
    'oregano': ['thyme', 'basil', 'marjoram'],
    'cinnamon': ['nutmeg', 'allspice'],
    
    // Condiments
    'salt': ['soy_sauce'],
    'pepper': ['cayenne', 'chili_powder'],
    'vinegar': ['lemon', 'lime'],
    
    // Other
    'water': [], // No substitutes for water
    'baking_powder': ['baking_soda'],
  };

  /// Gets substitutes for a specific ingredient ID
  ///
  /// [ingredientId] - The ID of the ingredient to find substitutes for
  ///
  /// Returns a list of substitute ingredient IDs, or empty list if none exist
  static List<String> getSubstitutes(String ingredientId) {
    return _substitutionMap[ingredientId] ?? [];
  }

  /// Gets substitute Ingredient objects for a specific ingredient ID
  ///
  /// [ingredientId] - The ID of the ingredient to find substitutes for
  ///
  /// Returns a list of Ingredient objects that can substitute the given ingredient
  static List<Ingredient> getSubstituteIngredients(String ingredientId) {
    final substituteIds = getSubstitutes(ingredientId);
    return substituteIds
        .map((id) => SampleData.findIngredientById(id))
        .where((ingredient) => ingredient != null)
        .cast<Ingredient>()
        .toList();
  }

  /// Checks if an ingredient has any substitutes defined
  ///
  /// [ingredientId] - The ID of the ingredient to check
  ///
  /// Returns true if substitutes exist, false otherwise
  static bool hasSubstitutes(String ingredientId) {
    return _substitutionMap.containsKey(ingredientId) && 
           _substitutionMap[ingredientId]!.isNotEmpty;
  }

  /// Gets substitutes for a list of missing ingredients
  ///
  /// [missingIngredients] - List of missing Ingredient objects
  ///
  /// Returns a map of missing Ingredient to its available substitutes
  static Map<Ingredient, List<Ingredient>> getSubstitutesForMissingIngredients(
    List<Ingredient> missingIngredients,
  ) {
    final result = <Ingredient, List<Ingredient>>{};
    
    for (final ingredient in missingIngredients) {
      final substitutes = getSubstituteIngredients(ingredient.id);
      if (substitutes.isNotEmpty) {
        result[ingredient] = substitutes;
      }
    }
    
    return result;
  }

  /// Checks if all missing ingredients have substitutes
  ///
  /// [missingIngredients] - List of missing Ingredient objects
  ///
  /// Returns true if ALL missing ingredients have at least one substitute
  static bool allMissingHaveSubstitutes(List<Ingredient> missingIngredients) {
    if (missingIngredients.isEmpty) return true; // Already have all ingredients
    
    // Check if ALL missing ingredients have substitutes
    return missingIngredients.every((ingredient) => hasSubstitutes(ingredient.id));
  }

  /// Gets the number of missing ingredients that have substitutes
  ///
  /// [missingIngredients] - List of missing Ingredient objects
  ///
  /// Returns the count of missing ingredients with available substitutes
  static int getMissingWithSubstitutesCount(List<Ingredient> missingIngredients) {
    return missingIngredients.where((ingredient) => hasSubstitutes(ingredient.id)).length;
  }

  /// Gets the number of missing ingredients without substitutes
  ///
  /// [missingIngredients] - List of missing Ingredient objects
  ///
  /// Returns the count of missing ingredients with NO substitutes
  static int getMissingWithoutSubstitutesCount(List<Ingredient> missingIngredients) {
    return missingIngredients.where((ingredient) => !hasSubstitutes(ingredient.id)).length;
  }

  /// Checks if a specific ingredient ID has substitutes
  ///
  /// [ingredientId] - The ingredient ID to check
  ///
  /// Returns true if substitutes exist
  static bool ingredientHasSubstitutes(String ingredientId) {
    return hasSubstitutes(ingredientId);
  }
}
