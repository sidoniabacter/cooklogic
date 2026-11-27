import 'package:shared_preferences/shared_preferences.dart';

/// Service for storing per-user favorite recipes using SharedPreferences
///
/// Favorites are bookmark-style: a list of recipe IDs per user with no cap.
/// Each user's list lives under its own key so profile saves, logout, and
/// account deletion never touch another user's favorites.
class FavoritesStorage {
  static const String _favoritesKeyPrefix = 'favorites_';

  /// Loads the favorite recipe IDs for [userId]; empty list when none
  static Future<List<String>> getFavorites(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('$_favoritesKeyPrefix$userId') ?? [];
  }

  /// Checks whether [recipeId] is in [userId]'s favorites
  static Future<bool> isFavorite(String userId, String recipeId) async {
    final favorites = await getFavorites(userId);
    return favorites.contains(recipeId);
  }

  /// Adds [recipeId] to [userId]'s favorites (no-op when already there)
  static Future<void> addFavorite(String userId, String recipeId) async {
    final favorites = await getFavorites(userId);
    if (favorites.contains(recipeId)) return;
    favorites.add(recipeId);
    await _saveFavorites(userId, favorites);
  }

  /// Removes [recipeId] from [userId]'s favorites (no-op when absent)
  static Future<void> removeFavorite(String userId, String recipeId) async {
    final favorites = await getFavorites(userId);
    if (!favorites.remove(recipeId)) return;
    await _saveFavorites(userId, favorites);
  }

  /// Adds the recipe when not favorited, removes it when it already is;
  /// returns the new favorite state
  static Future<bool> toggleFavorite(String userId, String recipeId) async {
    final favorites = await getFavorites(userId);
    if (favorites.contains(recipeId)) {
      favorites.remove(recipeId);
      await _saveFavorites(userId, favorites);
      return false;
    }
    favorites.add(recipeId);
    await _saveFavorites(userId, favorites);
    return true;
  }

  /// Removes the recipe from every user's favorites list
  ///
  /// Used when a favorited recipe is deleted everywhere.
  static Future<void> removeRecipeFromAllFavorites(String recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs
        .getKeys()
        .where((key) => key.startsWith(_favoritesKeyPrefix))
        .toList();
    for (final key in keys) {
      final favorites = prefs.getStringList(key) ?? [];
      if (favorites.remove(recipeId)) {
        await prefs.setStringList(key, favorites);
      }
    }
  }

  static Future<void> _saveFavorites(
    String userId,
    List<String> favorites,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('$_favoritesKeyPrefix$userId', favorites);
  }
}
