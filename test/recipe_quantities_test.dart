import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_cooklogic/models/recipe.dart';
import 'package:flutter_application_cooklogic/screens/add_recipe_screen.dart';

void main() {
  /// Creează o rețetă de test, cu cantitățile opționale [quantities].
  Recipe buildRecipe({Map<String, String>? quantities}) {
    return Recipe(
      id: 'r1',
      title: 'Scrambled Eggs',
      description: 'Classic scrambled eggs with a creamy texture',
      requiredIngredientIds: const ['egg', 'butter', 'salt', 'pepper'],
      ingredientQuantities: quantities ?? const {},
      instructions: 'Whisk, melt, cook, serve.',
      prepTimeMinutes: 10,
      servings: 2,
      category: 'breakfast',
      difficulty: 1.0,
    );
  }

  group('Recipe ingredientQuantities', () {
    test('defaults to an empty map when not provided', () {
      final recipe = buildRecipe();

      expect(recipe.ingredientQuantities, isEmpty);
    });

    test('toJson includes ingredientQuantities', () {
      final recipe = buildRecipe(
        quantities: const {'egg': '3 pieces', 'butter': '1 tbsp'},
      );

      final json = recipe.toJson();

      expect(json['ingredientQuantities'], {
        'egg': '3 pieces',
        'butter': '1 tbsp',
      });
    });

    test('fromJson reads ingredientQuantities', () {
      final json = buildRecipe(
        quantities: const {'egg': '3 pieces', 'salt': '1 pinch'},
      ).toJson();

      final recipe = Recipe.fromJson(json);

      expect(recipe.ingredientQuantities, {
        'egg': '3 pieces',
        'salt': '1 pinch',
      });
    });

    test('fromJson without ingredientQuantities keeps old recipes loadable',
        () {
      final json = buildRecipe().toJson()..remove('ingredientQuantities');

      final recipe = Recipe.fromJson(json);

      expect(recipe.ingredientQuantities, isEmpty);
    });

    test('copyWith can replace quantities and keeps them otherwise', () {
      final recipe = buildRecipe(quantities: const {'egg': '3 pieces'});
      final updated = recipe.copyWith(
        ingredientQuantities: const {'egg': '4 pieces', 'butter': '2 tbsp'},
      );

      expect(updated.ingredientQuantities, {
        'egg': '4 pieces',
        'butter': '2 tbsp',
      });
      expect(recipe.ingredientQuantities, {'egg': '3 pieces'});
      expect(updated.copyWith().ingredientQuantities, {
        'egg': '4 pieces',
        'butter': '2 tbsp',
      });
    });

    test('equality and hashCode account for quantities', () {
      final a = buildRecipe(quantities: const {'egg': '3 pieces'});
      final b = buildRecipe(quantities: const {'egg': '3 pieces'});
      final c = buildRecipe(quantities: const {'egg': '2 pieces'});

      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
    });
  });

  group('IngredientItem quantity', () {
    test('combines amount and unit', () {
      final item = IngredientItem(name: 'Flour', amount: '2', unit: 'cup');

      expect(item.quantity, '2 cup');
    });

    test('to taste needs no amount', () {
      final item = IngredientItem(name: 'Salt', amount: '', unit: 'to taste');

      expect(item.quantity, 'to taste');
    });

    test('returns null when no amount was typed', () {
      final item = IngredientItem(name: 'Pepper', amount: '', unit: 'tsp');

      expect(item.quantity, isNull);
    });

    test('copyWith keeps amount and unit when not changed', () {
      final item = IngredientItem(name: 'Eggs', amount: '3', unit: 'pieces');

      expect(item.copyWith(name: 'Egg').quantity, '3 pieces');
      expect(item.copyWith(unit: 'tbsp').quantity, '3 tbsp');
    });
  });

  group('validateQuantityAmount', () {
    test('accepts a plain number', () {
      expect(validateQuantityAmount('2'), isNull);
      expect(validateQuantityAmount('0.5'), isNull);
      expect(validateQuantityAmount('0,5'), isNull);
    });

    test('accepts a fraction', () {
      expect(validateQuantityAmount('1/3'), isNull);
      expect(validateQuantityAmount('3/4'), isNull);
    });

    test('accepts a mixed number', () {
      expect(validateQuantityAmount('1 1/3'), isNull);
      expect(validateQuantityAmount('2 3/4'), isNull);
    });

    test('allows empty amount (no quantity is valid)', () {
      expect(validateQuantityAmount(''), isNull);
      expect(validateQuantityAmount('   '), isNull);
      expect(validateQuantityAmount(null), isNull);
    });

    test('trims whitespace around a valid amount', () {
      expect(validateQuantityAmount(' 1/3 '), isNull);
    });

    test('rejects letters and other text', () {
      expect(validateQuantityAmount('abc'), isNotNull);
      expect(validateQuantityAmount('two'), isNotNull);
    });

    test('rejects malformed fractions', () {
      expect(validateQuantityAmount('1/'), isNotNull);
      expect(validateQuantityAmount('/3'), isNotNull);
      expect(validateQuantityAmount('1 2 3'), isNotNull);
      expect(validateQuantityAmount('1//3'), isNotNull);
    });

    test('rejects a fraction with 0 in the denominator', () {
      expect(validateQuantityAmount('1/0'), isNotNull);
      expect(validateQuantityAmount('1 1/0'), isNotNull);
    });
  });
}
