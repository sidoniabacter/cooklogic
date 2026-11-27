import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/models/user.dart';
import 'package:flutter_application_cooklogic/screens/recipe_detail_screen.dart';
import 'package:flutter_application_cooklogic/utils/favorites_storage.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  group('FavoritesStorage', () {
    test('getFavorites with empty storage returns an empty list', () async {
      expect(await FavoritesStorage.getFavorites('u1'), isEmpty);
    });

    test('addFavorite then isFavorite returns true', () async {
      await FavoritesStorage.addFavorite('u1', 'scrambled_eggs');

      expect(await FavoritesStorage.isFavorite('u1', 'scrambled_eggs'), isTrue);
      expect(
        await FavoritesStorage.getFavorites('u1'),
        ['scrambled_eggs'],
      );
    });

    test('removeFavorite deletes the entry and reports empty again', () async {
      await FavoritesStorage.addFavorite('u1', 'scrambled_eggs');

      await FavoritesStorage.removeFavorite('u1', 'scrambled_eggs');

      expect(await FavoritesStorage.isFavorite('u1', 'scrambled_eggs'), isFalse);
      expect(await FavoritesStorage.getFavorites('u1'), isEmpty);
    });

    test('toggleFavorite flips state and returns the new state', () async {
      final added = await FavoritesStorage.toggleFavorite('u1', 'omelette');
      final removed = await FavoritesStorage.toggleFavorite('u1', 'omelette');

      expect(added, isTrue);
      expect(removed, isFalse);
      expect(await FavoritesStorage.getFavorites('u1'), isEmpty);
    });

    test('favorites are kept per user', () async {
      await FavoritesStorage.addFavorite('u1', 'omelette');
      await FavoritesStorage.addFavorite('u2', 'pancakes');

      expect(
        await FavoritesStorage.isFavorite('u1', 'pancakes'),
        isFalse,
      );
      expect(
        await FavoritesStorage.isFavorite('u2', 'omelette'),
        isFalse,
      );
      expect(
        await FavoritesStorage.isFavorite('u2', 'pancakes'),
        isTrue,
      );
    });

    test('addFavorite twice does not duplicate the entry', () async {
      await FavoritesStorage.addFavorite('u1', 'omelette');
      await FavoritesStorage.addFavorite('u1', 'omelette');

      expect(await FavoritesStorage.getFavorites('u1'), ['omelette']);
    });

    test('removeRecipeFromAllFavorites cleans every user list', () async {
      await FavoritesStorage.addFavorite('u1', 'omelette');
      await FavoritesStorage.addFavorite('u1', 'pancakes');
      await FavoritesStorage.addFavorite('u2', 'omelette');

      await FavoritesStorage.removeRecipeFromAllFavorites('omelette');

      expect(await FavoritesStorage.getFavorites('u1'), ['pancakes']);
      expect(await FavoritesStorage.getFavorites('u2'), isEmpty);
    });
  });

  group('RecipeDetailScreen bookmark button', () {
    testWidgets('shows a log-in prompt and saves nothing without a user', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RecipeDetailScreen(
            recipe: SampleData.recipes.first,
            userIngredientIds: const [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pumpAndSettle();

      expect(find.text('Log in to save favorites'), findsOneWidget);
      // Still shows the unfilled bookmark
      expect(find.byIcon(Icons.bookmark), findsNothing);
    });

    testWidgets('logged-in user toggles the bookmark on and off', (
      tester,
    ) async {
      final user = User(id: 'u1', name: 'Tester', recipeIds: []);
      SharedPreferences.setMockInitialValues({
        'current_user_id': 'u1',
        'user_u1': jsonEncode(user.toJson()),
      });

      await tester.pumpWidget(
        MaterialApp(
          home: RecipeDetailScreen(
            recipe: SampleData.recipes.first,
            userIngredientIds: const [],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap once: recipe becomes a favorite, icon fills
      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(find.text('⭐ Recipe added to favorites!'), findsOneWidget);
      expect(
        await FavoritesStorage.isFavorite('u1', SampleData.recipes.first.id),
        isTrue,
      );

      // Tap again: favorite removed, icon unfills
      await tester.tap(find.byIcon(Icons.bookmark));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark_border), findsOneWidget);
      expect(find.text('Recipe removed from favorites'), findsOneWidget);
      expect(
        await FavoritesStorage.isFavorite('u1', SampleData.recipes.first.id),
        isFalse,
      );
    });
  });
}
