import 'ingredient.dart';
import '../data/sample_data.dart';
import '../utils/ingredient_substitutes.dart';

/// Model for a recipe in the CookLogic app
///
/// A recipe contains a list of required ingredients and instructions
/// for preparing the dish.
class Recipe {
  final String id;
  final String title;
  final String description;
  final List<String> requiredIngredientIds; // List of ingredient IDs needed
  final Map<String, String>
  ingredientQuantities; // Ingredient ID -> quantity, e.g. "2 tbsp", "6 pieces"
  final String instructions;
  final int prepTimeMinutes; // Preparation time in minutes
  final int servings; // Number of servings
  final String? imageUrl; // Optional: URL to recipe image
  final String category; // e.g., "breakfast", "lunch", "dinner", "dessert"
  final double difficulty; // 1.0 (easy) to 5.0 (hard)

  /// Creates a new Recipe
  ///
  /// [id] - Unique identifier for the recipe
  /// [title] - Name of the recipe (e.g., "Scrambled Eggs")
  /// [description] - Brief description of the dish
  /// [requiredIngredientIds] - List of ingredient IDs needed for this recipe
  /// [instructions] - Step-by-step instructions for preparing the dish
  /// [prepTimeMinutes] - Preparation time in minutes
  /// [servings] - Number of servings this recipe makes
  /// [imageUrl] - Optional URL to a recipe image
  /// [category] - Category of the recipe
  /// [difficulty] - Difficulty level from 1.0 (easy) to 5.0 (hard)
  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredIngredientIds,
    this.ingredientQuantities = const {},
    required this.instructions,
    this.prepTimeMinutes = 0,
    this.servings = 1,
    this.imageUrl,
    this.category = 'other',
    this.difficulty = 1.0,
  });

  /// Creates a Recipe from JSON data
  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      requiredIngredientIds: List<String>.from(json['requiredIngredientIds'] as List),
      ingredientQuantities:
          (json['ingredientQuantities'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(key, value as String),
          ) ??
          const {},
      instructions: json['instructions'] as String,
      prepTimeMinutes: json['prepTimeMinutes'] as int? ?? 0,
      servings: json['servings'] as int? ?? 1,
      imageUrl: json['imageUrl'] as String?,
      category: json['category'] as String? ?? 'other',
      difficulty: (json['difficulty'] as num?)?.toDouble() ?? 1.0,
    );
  }

  /// Converts this Recipe to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'requiredIngredientIds': requiredIngredientIds,
    'ingredientQuantities': ingredientQuantities,
    'instructions': instructions,
    'prepTimeMinutes': prepTimeMinutes,
    'servings': servings,
    'imageUrl': imageUrl,
    'category': category,
    'difficulty': difficulty,
  };

  /// Creates a copy of this Recipe with optional changes
  Recipe copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? requiredIngredientIds,
    Map<String, String>? ingredientQuantities,
    String? instructions,
    int? prepTimeMinutes,
    int? servings,
    String? imageUrl,
    String? category,
    double? difficulty,
  }) {
    return Recipe(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      requiredIngredientIds: requiredIngredientIds ?? this.requiredIngredientIds,
      ingredientQuantities: ingredientQuantities ?? this.ingredientQuantities,
      instructions: instructions ?? this.instructions,
      prepTimeMinutes: prepTimeMinutes ?? this.prepTimeMinutes,
      servings: servings ?? this.servings,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
    );
  }

  /// Calculates the match percentage between user's ingredients and this recipe
  ///
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns a double between 0.0 and 1.0 representing the percentage match
  /// 0.0 = no ingredients match
  /// 1.0 = all required ingredients are available
  double calculateMatchPercentage(List<String> userIngredientIds) {
    return calculateMatchPercentageFromSet(userIngredientIds.toSet());
  }

  /// Calculates the match percentage from a Set of the user's ingredient IDs
  ///
  /// Same result as [calculateMatchPercentage], but the Set lookup is O(1)
  /// per required ingredient. Use this when the same ingredient IDs are
  /// checked against many recipes in one pass (e.g. list filtering/sorting),
  /// converting the list to a Set once via [calculateMatchPercentages].
  ///
  /// [userIngredientIds] - Set of ingredient IDs that the user has
  ///
  /// Returns a double between 0.0 and 1.0 representing the percentage match
  /// 0.0 = no ingredients match
  /// 1.0 = all required ingredients are available
  double calculateMatchPercentageFromSet(Set<String> userIngredientIds) {
    if (requiredIngredientIds.isEmpty) return 0.0;

    // Count how many required ingredients the user has
    final matchingCount = requiredIngredientIds
        .where((ingredientId) => userIngredientIds.contains(ingredientId))
        .length;

    // Calculate percentage
    return matchingCount / requiredIngredientIds.length;
  }

  /// Checks if this recipe can be made with the user's ingredients
  ///
  /// [userIngredientIds] - List of ingredient IDs that the user has
  /// [minMatchThreshold] - Minimum match percentage required (default: 1.0 = 100%)
  ///
  /// Returns true if the recipe can be made (meets or exceeds the threshold)
  bool canBeMadeWith(
    List<String> userIngredientIds, {
    double minMatchThreshold = 1.0,
  }) {
    return calculateMatchPercentage(userIngredientIds) >= minMatchThreshold;
  }

  /// Gets the list of missing ingredients for this recipe
  ///
  /// [userIngredientIds] - List of ingredient IDs that the user has
  /// [allIngredients] - Complete list of all available ingredients
  ///
  /// Returns a list of Ingredient objects that are required but missing
  List<Ingredient> getMissingIngredients(
    List<String> userIngredientIds,
    List<Ingredient> allIngredients,
  ) {
    final missingIds = requiredIngredientIds
        .where((id) => !userIngredientIds.contains(id))
        .toList();

    return allIngredients.where((ingredient) => missingIds.contains(ingredient.id)).toList();
  }

  /// Gets the list of ingredients that the user has for this recipe
  ///
  /// [userIngredientIds] - List of ingredient IDs that the user has
  /// [allIngredients] - Complete list of all available ingredients
  ///
  /// Returns a list of Ingredient objects that the user has and are required
  List<Ingredient> getAvailableIngredients(
    List<String> userIngredientIds,
    List<Ingredient> allIngredients,
  ) {
    final availableIds = requiredIngredientIds
        .where((id) => userIngredientIds.contains(id))
        .toList();

    return allIngredients.where((ingredient) => availableIds.contains(ingredient.id)).toList();
  }

  /// Gets missing ingredients with their available substitutes
  ///
  /// [userIngredientIds] - List of ingredient IDs that the user has
  /// [allIngredients] - Complete list of all available ingredients
  ///
  /// Returns a map of missing Ingredient to list of substitute Ingredients
  Map<Ingredient, List<Ingredient>> getMissingIngredientsWithSubstitutes(
    List<String> userIngredientIds,
    List<Ingredient> allIngredients,
  ) {
    final missing = getMissingIngredients(userIngredientIds, allIngredients);
    return IngredientSubstitutes.getSubstitutesForMissingIngredients(missing);
  }

  /// Checks if this recipe can be made with substitutions
  ///
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns true if ALL missing ingredients have at least one substitute
  bool canBeMadeWithSubstitutions(List<String> userIngredientIds) {
    final missing = getMissingIngredients(userIngredientIds, SampleData.ingredients);
    return IngredientSubstitutes.allMissingHaveSubstitutes(missing);
  }

  /// Calculates the match percentage including substitutions
  ///
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns a double representing the effective match percentage (0.0 to 1.0)
  /// considering that missing ingredients with substitutes count as partial matches
  double calculateMatchPercentageWithSubstitutions(List<String> userIngredientIds) {
    if (requiredIngredientIds.isEmpty) return 0.0;

    final missing = getMissingIngredients(userIngredientIds, SampleData.ingredients);
    final missingCount = missing.length;
    final totalCount = requiredIngredientIds.length;

    if (missingCount == 0) return 1.0;

    // Count how many missing ingredients have substitutes
    final withSubstitutes = missing
        .where((ingredient) => IngredientSubstitutes.hasSubstitutes(ingredient.id))
        .length;

    // Calculate effective match:
    // - Each ingredient with substitute counts as 0.75 (partial match)
    // - Each ingredient without substitute counts as 0 (no match)
    // - Each available ingredient counts as 1.0 (full match)
    final availableCount = totalCount - missingCount;
    final effectiveScore = availableCount + (withSubstitutes * 0.75);

    return effectiveScore / totalCount;
  }

  /// Gets the substitution status for this recipe
  ///
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns a map with substitution information
  Map<String, dynamic> getSubstitutionStatus(List<String> userIngredientIds) {
    final missing = getMissingIngredients(userIngredientIds, SampleData.ingredients);
    final missingCount = missing.length;

    if (missingCount == 0) {
      return {
        'status': 'perfect',
        'missingCount': 0,
        'withSubstitutes': 0,
        'withoutSubstitutes': 0,
        'canBeMade': true,
        'canBeMadeWithSubstitutions': true,
      };
    }

    final withSubstitutes = IngredientSubstitutes.getMissingWithSubstitutesCount(missing);
    final withoutSubstitutes = missingCount - withSubstitutes;
    final canBeMade = missingCount == 0;
    final canBeMadeWithSubs = withoutSubstitutes == 0;

    String status;
    if (canBeMade) {
      status = 'perfect';
    } else if (canBeMadeWithSubs) {
      status = 'makeable_with_substitutions';
    } else if (withSubstitutes > 0) {
      status = 'partial_with_substitutions';
    } else {
      status = 'not_makeable';
    }

    return {
      'status': status,
      'missingCount': missingCount,
      'withSubstitutes': withSubstitutes,
      'withoutSubstitutes': withoutSubstitutes,
      'canBeMade': canBeMade,
      'canBeMadeWithSubstitutions': canBeMadeWithSubs,
    };
  }

  @override
  /// Întoarce o reprezentare textuală a obiectului.
  String toString() {
    return 'Recipe(id: $id, title: $title, requiredIngredients: $requiredIngredientIds, quantities: $ingredientQuantities)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Recipe &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.requiredIngredientIds == requiredIngredientIds &&
        other.ingredientQuantities == ingredientQuantities &&
        other.instructions == instructions &&
        other.prepTimeMinutes == prepTimeMinutes &&
        other.servings == servings &&
        other.imageUrl == imageUrl &&
        other.category == category &&
        other.difficulty == difficulty;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        requiredIngredientIds.hashCode ^
        ingredientQuantities.hashCode ^
        instructions.hashCode ^
        prepTimeMinutes.hashCode ^
        servings.hashCode ^
        imageUrl.hashCode ^
        category.hashCode ^
        difficulty.hashCode;
  }
}
