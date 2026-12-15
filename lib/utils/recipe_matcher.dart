import '../models/recipe.dart';

/// Utility class for matching recipes based on available ingredients
///
/// This class provides methods to find recipes that can be made with
/// the ingredients a user has available.
class RecipeMatcher {
  /// Calculates the match percentage for every recipe in one pass
  ///
  /// Converts [userIngredientIds] to a Set once and computes each recipe's
  /// match percentage from it, so callers can filter, sort, and display
  /// scores without recalculating them per use.
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns each recipe mapped to its match percentage (0.0 to 1.0)
  static Map<Recipe, double> calculateMatchPercentages({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    final userSet = userIngredientIds.toSet();
    return {
      for (final recipe in allRecipes) recipe: recipe.calculateMatchPercentageFromSet(userSet),
    };
  }

  /// Filters recipes whose score in [matchScores] meets [minMatchThreshold]
  /// and sorts them by match percentage (descending)
  ///
  /// Companion to [calculateMatchPercentages]; equivalent to
  /// [findMatchingRecipes] but reuses the precomputed scores instead of
  /// recalculating them.
  ///
  /// [matchScores] - Recipes mapped to their match percentage, as returned
  /// by [calculateMatchPercentages]
  /// [minMatchThreshold] - Minimum match percentage required (default: 0.5 = 50%)
  ///
  /// Returns a list of matching recipes, sorted by match percentage (descending)
  static List<Recipe> findMatchingRecipesFromScores(
    Map<Recipe, double> matchScores, {
    double minMatchThreshold = 0.5,
  }) {
    final matchingRecipes = matchScores.entries
        .where((entry) => entry.value >= minMatchThreshold)
        .map((entry) => entry.key)
        .toList();

    matchingRecipes.sort(
      (a, b) => matchScores[b]!.compareTo(matchScores[a]!),
    );

    return matchingRecipes;
  }

  /// Finds all recipes that match the user's ingredients
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  /// [minMatchThreshold] - Minimum match percentage required (default: 0.5 = 50%)
  ///
  /// Returns a list of matching recipes, sorted by match percentage (descending)
  static List<Recipe> findMatchingRecipes({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
    double minMatchThreshold = 0.5,
  }) {
    // Filter recipes that meet the minimum threshold
    final matchingRecipes = allRecipes.where((recipe) {
      return recipe.calculateMatchPercentage(userIngredientIds) >= minMatchThreshold;
    }).toList();

    // Sort by match percentage (highest first)
    matchingRecipes.sort((a, b) {
      final matchA = a.calculateMatchPercentage(userIngredientIds);
      final matchB = b.calculateMatchPercentage(userIngredientIds);
      return matchB.compareTo(matchA); // Descending order
    });

    return matchingRecipes;
  }

  /// Finds recipes with exact matches (100% match)
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns a list of recipes where the user has ALL required ingredients
  static List<Recipe> findExactMatches({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    return allRecipes.where((recipe) {
      return recipe.canBeMadeWith(userIngredientIds, minMatchThreshold: 1.0);
    }).toList();
  }

  /// Finds recipes that can be made with the user's ingredients
  /// but may be missing some optional ingredients
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  /// [minMatchThreshold] - Minimum match percentage (default: 0.7 = 70%)
  ///
  /// Returns a list of partial matches
  static List<Recipe> findPartialMatches({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
    double minMatchThreshold = 0.7,
  }) {
    return allRecipes.where((recipe) {
      final matchPercentage = recipe.calculateMatchPercentage(userIngredientIds);
      return matchPercentage >= minMatchThreshold && matchPercentage < 1.0;
    }).toList();
  }

  /// Groups recipes by match percentage categories
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns a map with keys as match percentage ranges and values as lists of recipes
  static Map<String, List<Recipe>> groupByMatchQuality({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    final exactMatches = findExactMatches(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    final highMatches = findPartialMatches(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
      minMatchThreshold: 0.7,
    );

    final mediumMatches =
        findPartialMatches(
          allRecipes: allRecipes,
          userIngredientIds: userIngredientIds,
          minMatchThreshold: 0.5,
        ).where((recipe) {
          return !highMatches.contains(recipe) &&
              recipe.calculateMatchPercentage(userIngredientIds) < 0.7;
        }).toList();

    final lowMatches = allRecipes.where((recipe) {
      final matchPercentage = recipe.calculateMatchPercentage(userIngredientIds);
      return matchPercentage >= 0.2 && matchPercentage < 0.5;
    }).toList();

    return {
      'Exact Matches (100%)': exactMatches,
      'High Matches (70-99%)': highMatches,
      'Medium Matches (50-69%)': mediumMatches,
      'Low Matches (20-49%)': lowMatches,
    };
  }

  /// Finds the best matching recipe
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  /// [minMatchThreshold] - Minimum match percentage required
  ///
  /// Returns the recipe with the highest match percentage, or null if none match
  static Recipe? findBestMatch({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
    double minMatchThreshold = 0.0,
  }) {
    final matchingRecipes = findMatchingRecipes(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
      minMatchThreshold: minMatchThreshold,
    );

    return matchingRecipes.isNotEmpty ? matchingRecipes.first : null;
  }

  /// Calculates statistics about the matching from precomputed scores
  ///
  /// Companion to [calculateMatchPercentages]; equivalent to
  /// [getMatchingStats] but derives all counts from [matchScores] instead
  /// of re-running the matching and sorting passes.
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [matchScores] - Recipes mapped to their match percentage, as returned
  /// by [calculateMatchPercentages]
  ///
  /// Returns a map with matching statistics
  static Map<String, dynamic> getMatchingStatsFromScores({
    required List<Recipe> allRecipes,
    required Map<Recipe, double> matchScores,
  }) {
    var totalMatchScore = 0.0;
    var totalMatches = 0;
    var exactMatchCount = 0;
    double bestMatchPercentage = 0.0;

    for (final score in matchScores.values) {
      totalMatchScore += score;
      if (score >= 0.5) totalMatches++;
      if (score >= 1.0) exactMatchCount++;
      if (score > bestMatchPercentage) bestMatchPercentage = score;
    }

    final totalRecipes = allRecipes.length;
    final matchPercentage = totalRecipes > 0 ? totalMatches / totalRecipes : 0.0;
    final averageMatch = totalRecipes > 0 ? totalMatchScore / totalRecipes : 0.0;

    return {
      'totalRecipes': totalRecipes,
      'totalMatches': totalMatches,
      'exactMatches': exactMatchCount,
      'partialMatches': totalMatches - exactMatchCount,
      'matchPercentage': matchPercentage,
      'averageMatchScore': averageMatch,
      'bestMatchPercentage': bestMatchPercentage,
    };
  }

  /// Calculates statistics about the matching
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns a map with matching statistics
  static Map<String, dynamic> getMatchingStats({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    final matchingRecipes = findMatchingRecipes(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    final exactMatches = findExactMatches(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    final totalRecipes = allRecipes.length;
    final totalMatches = matchingRecipes.length;
    final exactMatchCount = exactMatches.length;
    final matchPercentage = totalRecipes > 0 ? totalMatches / totalRecipes : 0.0;

    // Calculate average match percentage for all recipes
    double totalMatchScore = 0.0;
    for (final recipe in allRecipes) {
      totalMatchScore += recipe.calculateMatchPercentage(userIngredientIds);
    }
    final averageMatch = totalRecipes > 0 ? totalMatchScore / totalRecipes : 0.0;

    return {
      'totalRecipes': totalRecipes,
      'totalMatches': totalMatches,
      'exactMatches': exactMatchCount,
      'partialMatches': totalMatches - exactMatchCount,
      'matchPercentage': matchPercentage,
      'averageMatchScore': averageMatch,
      'bestMatchPercentage': matchingRecipes.isNotEmpty
          ? matchingRecipes.first.calculateMatchPercentage(userIngredientIds)
          : 0.0,
    };
  }

  /// Finds recipes that can be made with substitutions
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  /// [minMatchThreshold] - Minimum match percentage required (default: 0.0)
  ///
  /// Returns a list of recipes where ALL missing ingredients have substitutes,
  /// sorted by match percentage (descending)
  static List<Recipe> findRecipesMakeableWithSubstitutions({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
    double minMatchThreshold = 0.0,
  }) {
    final matchingRecipes = allRecipes.where((recipe) {
      final matchPercentage = recipe.calculateMatchPercentage(userIngredientIds);
      final canBeMadeWithSubs = recipe.canBeMadeWithSubstitutions(userIngredientIds);
      return matchPercentage >= minMatchThreshold && canBeMadeWithSubs;
    }).toList();

    // Sort by match percentage (highest first)
    matchingRecipes.sort((a, b) {
      final matchA = a.calculateMatchPercentage(userIngredientIds);
      final matchB = b.calculateMatchPercentage(userIngredientIds);
      return matchB.compareTo(matchA);
    });

    return matchingRecipes;
  }

  /// Groups recipes by substitution status
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns a map with keys as status categories and values as lists of recipes
  static Map<String, List<Recipe>> groupBySubstitutionStatus({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    final perfectMatches = findExactMatches(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    final makeableWithSubs = findRecipesMakeableWithSubstitutions(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    ).where((recipe) => !perfectMatches.contains(recipe)).toList();

    final partialWithSubs = allRecipes.where((recipe) {
      final status = recipe.getSubstitutionStatus(userIngredientIds);
      return status['status'] == 'partial_with_substitutions' &&
          !perfectMatches.contains(recipe) &&
          !makeableWithSubs.contains(recipe);
    }).toList();

    final notMakeable = allRecipes.where((recipe) {
      final status = recipe.getSubstitutionStatus(userIngredientIds);
      return status['status'] == 'not_makeable' &&
          !perfectMatches.contains(recipe) &&
          !makeableWithSubs.contains(recipe) &&
          !partialWithSubs.contains(recipe);
    }).toList();

    return {
      'Perfect Matches': perfectMatches,
      'Makeable with Substitutions': makeableWithSubs,
      'Partial with Substitutions': partialWithSubs,
      'Not Makeable': notMakeable,
    };
  }

  /// Finds the best matching recipe including substitutions
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns the best matching recipe (considering substitutions), or null if none
  static Recipe? findBestMatchWithSubstitutions({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    // First try perfect matches
    final perfectMatches = findExactMatches(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );
    if (perfectMatches.isNotEmpty) {
      return perfectMatches.first;
    }

    // Then try makeable with substitutions
    final makeableWithSubs = findRecipesMakeableWithSubstitutions(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );
    if (makeableWithSubs.isNotEmpty) {
      return makeableWithSubs.first;
    }

    // Then try partial with substitutions
    final partialWithSubs = allRecipes.where((recipe) {
      final status = recipe.getSubstitutionStatus(userIngredientIds);
      return status['status'] == 'partial_with_substitutions';
    }).toList();
    if (partialWithSubs.isNotEmpty) {
      return partialWithSubs.first;
    }

    // Finally, return any match
    final anyMatches = findMatchingRecipes(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
      minMatchThreshold: 0.0,
    );
    return anyMatches.isNotEmpty ? anyMatches.first : null;
  }

  /// Calculates statistics including substitution information
  ///
  /// [allRecipes] - Complete list of all available recipes
  /// [userIngredientIds] - List of ingredient IDs that the user has
  ///
  /// Returns a map with matching and substitution statistics
  static Map<String, dynamic> getMatchingStatsWithSubstitutions({
    required List<Recipe> allRecipes,
    required List<String> userIngredientIds,
  }) {
    final stats = getMatchingStats(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    final groups = groupBySubstitutionStatus(
      allRecipes: allRecipes,
      userIngredientIds: userIngredientIds,
    );

    stats.addAll({
      'perfectMatchCount': groups['Perfect Matches']?.length ?? 0,
      'makeableWithSubstitutionsCount': groups['Makeable with Substitutions']?.length ?? 0,
      'partialWithSubstitutionsCount': groups['Partial with Substitutions']?.length ?? 0,
      'notMakeableCount': groups['Not Makeable']?.length ?? 0,
    });

    return stats;
  }
}
