import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/models/recipe.dart';
import 'package:flutter_application_cooklogic/utils/recipe_matcher.dart';

void main() {
  final userIngredients = <String>['egg', 'butter', 'milk', 'flour', 'tomato'];

  /// Creează o rețetă de test cu [id] și [requiredIngredientIds] date.
  Recipe buildRecipe({
    required String id,
    required List<String> requiredIngredientIds,
  }) {
    return Recipe(
      id: id,
      title: 'Recipe $id',
      description: 'Test recipe',
      requiredIngredientIds: requiredIngredientIds,
      instructions: 'Steps.',
      prepTimeMinutes: 10,
      servings: 1,
      category: 'lunch',
      difficulty: 1.0,
    );
  }

  group('calculateMatchPercentages (one-pass scores)', () {
    test('matches calculateMatchPercentage for every sample recipe', () {
      final scores = RecipeMatcher.calculateMatchPercentages(
        allRecipes: SampleData.recipes,
        userIngredientIds: userIngredients,
      );

      expect(scores.length, SampleData.recipes.length);
      for (final recipe in SampleData.recipes) {
        expect(
          scores[recipe],
          recipe.calculateMatchPercentage(userIngredients),
          reason: 'score mismatch for ${recipe.id}',
        );
      }
    });

    test('calculateMatchPercentageFromSet equals calculateMatchPercentage', () {
      final recipe = buildRecipe(
        id: 'set_check',
        requiredIngredientIds: const ['egg', 'salt', 'pepper'],
      );

      expect(
        recipe.calculateMatchPercentageFromSet(userIngredients.toSet()),
        recipe.calculateMatchPercentage(userIngredients),
      );
      expect(recipe.calculateMatchPercentageFromSet(<String>{}), 0.0);
    });
  });

  group('findMatchingRecipesFromScores (precomputed sort)', () {
    test('produces the same order as findMatchingRecipes on sample data', () {
      for (final threshold in <double>[0.0, 0.25, 0.5, 0.75, 1.0]) {
        final scores = RecipeMatcher.calculateMatchPercentages(
          allRecipes: SampleData.recipes,
          userIngredientIds: userIngredients,
        );

        final fromScores = RecipeMatcher.findMatchingRecipesFromScores(
          scores,
          minMatchThreshold: threshold,
        );
        final legacy = RecipeMatcher.findMatchingRecipes(
          allRecipes: SampleData.recipes,
          userIngredientIds: userIngredients,
          minMatchThreshold: threshold,
        );

        expect(
          fromScores.map((r) => r.id).toList(),
          legacy.map((r) => r.id).toList(),
          reason: 'order differs from legacy at threshold $threshold',
        );
      }
    });

    test('filters out recipes below the threshold', () {
      final low = buildRecipe(id: 'low', requiredIngredientIds: const ['egg', 'salt', 'pepper']);
      final high = buildRecipe(id: 'high', requiredIngredientIds: const ['egg', 'butter']);
      final scores = RecipeMatcher.calculateMatchPercentages(
        allRecipes: [low, high],
        userIngredientIds: userIngredients,
      );

      final matches = RecipeMatcher.findMatchingRecipesFromScores(
        scores,
        minMatchThreshold: 0.5,
      );

      expect(matches.map((r) => r.id), ['high']);
    });
  });

  group('getMatchingStatsFromScores (precomputed stats)', () {
    test('matches getMatchingStats on sample data', () {
      final scores = RecipeMatcher.calculateMatchPercentages(
        allRecipes: SampleData.recipes,
        userIngredientIds: userIngredients,
      );

      final fromScores = RecipeMatcher.getMatchingStatsFromScores(
        allRecipes: SampleData.recipes,
        matchScores: scores,
      );
      final legacy = RecipeMatcher.getMatchingStats(
        allRecipes: SampleData.recipes,
        userIngredientIds: userIngredients,
      );

      expect(fromScores.keys, legacy.keys);
      for (final key in legacy.keys) {
        expect(fromScores[key], legacy[key], reason: 'stat mismatch for $key');
      }
    });

    test('handles an empty recipe list', () {
      final stats = RecipeMatcher.getMatchingStatsFromScores(
        allRecipes: const [],
        matchScores: const {},
      );

      expect(stats['totalRecipes'], 0);
      expect(stats['totalMatches'], 0);
      expect(stats['bestMatchPercentage'], 0.0);
      expect(stats['averageMatchScore'], 0.0);
    });
  });
}
