import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/main.dart';
import 'package:flutter_application_cooklogic/models/user.dart';
import 'package:flutter_application_cooklogic/screens/login_screen.dart';
import 'package:flutter_application_cooklogic/screens/recipe_detail_screen.dart';
import 'package:flutter_application_cooklogic/utils/favorites_storage.dart';
import 'package:flutter_application_cooklogic/utils/user_storage.dart';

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
      // Încă arată marcajul necompletat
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

      // O atingere: rețeta devine favorit, iar icoana se completează
      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.bookmark), findsOneWidget);
      expect(find.text('⭐ Recipe added to favorites!'), findsOneWidget);
      expect(
        await FavoritesStorage.isFavorite('u1', SampleData.recipes.first.id),
        isTrue,
      );

      // Încă o atingere: favoritul este șters, iar icoana se golește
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

  testWidgets('logging out and back in restores the same account favorites', (
    tester,
  ) async {
    final user = User(id: 'u1', name: 'Tester');
    final recipeId = SampleData.recipes.first.id;
    await UserStorage.loginUser(user);
    await FavoritesStorage.addFavorite(user.id, recipeId);

    await tester.pumpWidget(const CookLogicApp());
    await tester.ensureVisible(find.text('PLAY NOW'));
    await tester.tap(find.text('PLAY NOW'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Logout'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(await UserStorage.loadCurrentUserId(), isNull);
    expect(await UserStorage.loadUser(user.id), isNotNull);
    expect(
      (await UserStorage.getAllUsers()).map((savedUser) => savedUser.id),
      contains(user.id),
    );

    await tester.enterText(find.byType(TextFormField), user.name);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(await UserStorage.loadCurrentUserId(), user.id);
    expect(await FavoritesStorage.getFavorites(user.id), [recipeId]);
    expect(find.text('Favorites (1)'), findsOneWidget);
    expect(find.text(SampleData.recipes.first.title), findsOneWidget);
  });
}
