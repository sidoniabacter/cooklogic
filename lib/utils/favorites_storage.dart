import 'package:shared_preferences/shared_preferences.dart';

/// Serviciu pentru stocarea rețetelor favorite ale fiecărui utilizator,
/// folosind SharedPreferences
///
/// Favoritele sunt ca niște semne de carte: o listă de ID-uri de rețete per
/// utilizator, fără limită. Fiecare listă a utilizatorului stă sub propria
/// cheie, astfel încât salveările de profil, deconectarea și ștergerea
/// contului nu ating favoritele altui utilizator.
class FavoritesStorage {
  static const String _favoritesKeyPrefix = 'favorites_';

  /// Încarcă ID-urile rețetelor favorite pentru [userId]; listă goală dacă nu există
  static Future<List<String>> getFavorites(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('$_favoritesKeyPrefix$userId') ?? [];
  }

  /// Verifică dacă [recipeId] se află în favoritele lui [userId]
  static Future<bool> isFavorite(String userId, String recipeId) async {
    final favorites = await getFavorites(userId);
    return favorites.contains(recipeId);
  }

  /// Adaugă [recipeId] la favoritele lui [userId] (fără efect dacă deja există)
  static Future<void> addFavorite(String userId, String recipeId) async {
    final favorites = await getFavorites(userId);
    if (favorites.contains(recipeId)) return;

    favorites.add(recipeId);

    await _saveFavorites(userId, favorites);
  }

  /// Șterge [recipeId] din favoritele lui [userId] (fără efect dacă lipsește)
  static Future<void> removeFavorite(String userId, String recipeId) async {
    final favorites = await getFavorites(userId);
    if (!favorites.remove(recipeId)) return;

    await _saveFavorites(userId, favorites);
  }

  /// Adaugă rețeta când nu e la favorite, o șterge când deja e;
  /// întoarce noua stare de favorit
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

  /// Șterge rețeta din lista de favorite a tuturor utilizatorilor
  ///
  /// Se folosește când o rețetă favorită este ștearsă peste tot.
  static Future<void> removeRecipeFromAllFavorites(String recipeId) async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((key) => key.startsWith(_favoritesKeyPrefix)).toList();
    for (final key in keys) {
      final favorites = prefs.getStringList(key) ?? [];
      if (favorites.remove(recipeId)) {
        await prefs.setStringList(key, favorites);
      }
    }
  }

  /// Salvează lista de favorite a lui [userId] în SharedPreferences
  static Future<void> _saveFavorites(
    String userId,
    List<String> favorites,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('$_favoritesKeyPrefix$userId', favorites);
  }
}
