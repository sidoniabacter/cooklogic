import 'package:shared_preferences/shared_preferences.dart';

import 'dart:convert';

import '../models/user.dart';

/// Serviciu pentru stocarea și recuperarea utilizatorilor cu SharedPreferences
///
/// Oferă stocare locală pentru datele utilizatorilor, fără a cere un backend
class UserStorage {
  static const String _currentUserIdKey = 'current_user_id';
  static const String _usersKeyPrefix = 'user_';
  static const String _allUsersKey = 'all_users';

  /// Salvează un utilizator în stocare
  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = jsonEncode(user.toJson());
    await prefs.setString('$_usersKeyPrefix${user.id}', userJson);
  }

  /// Salvează un utilizator și îl marchează ca autentificat
  ///
  /// Înregistrează utilizatorul în lista tuturor utilizatorilor (astfel încât
  /// butonul de profil să îl găsească) și îi salvează ID-ul ca utilizator curent
  static Future<void> loginUser(User user) async {
    await saveUser(user);

    final users = await loadAllUsers();
    final index = users.indexWhere((u) => u.id == user.id);
    if (index >= 0) {
      users[index] = user;
    } else {
      users.add(user);
    }

    await saveAllUsers(users);

    await saveCurrentUserId(user.id);
  }

  /// Încarcă un utilizator după ID
  static Future<User?> loadUser(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('$_usersKeyPrefix$userId');
    if (userJson == null) return null;
    return User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
  }

  /// Salvează ID-ul utilizatorului curent
  static Future<void> saveCurrentUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserIdKey, userId);
  }

  /// Încarcă ID-ul utilizatorului curent
  static Future<String?> loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserIdKey);
  }

  /// Încarcă utilizatorul curent
  static Future<User?> loadCurrentUser() async {
    final userId = await loadCurrentUserId();
    if (userId == null) return null;

    return loadUser(userId);
  }

  /// Șterge utilizatorul curent
  static Future<void> clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserIdKey);
  }

  /// Salvează toți utilizatorii deodată
  static Future<void> saveAllUsers(List<User> users) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = users.map((u) => jsonEncode(u.toJson())).toList();
    await prefs.setStringList(_allUsersKey, usersJson);
  }

  /// Încarcă toți utilizatorii
  static Future<List<User>> loadAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getStringList(_allUsersKey) ?? [];
    return usersJson
        .map((json) => User.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList();
  }

  /// Ia toți utilizatorii (alias pentru loadAllUsers)
  static Future<List<User>> getAllUsers() async => loadAllUsers();

  /// Șterge un utilizator după ID
  static Future<void> deleteUser(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_usersKeyPrefix$userId');

    // Șterge din lista tuturor utilizatorilor, dacă există
    final allUsers = await loadAllUsers();
    final filteredUsers = allUsers.where((u) => u.id != userId).toList();

    await saveAllUsers(filteredUsers);

    // Dacă acesta era utilizatorul curent, îl șterge
    final currentUserId = await loadCurrentUserId();
    if (currentUserId == userId) {
      await clearCurrentUser();
    }
  }

  /// Șterge toate datele utilizatorilor
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith(_usersKeyPrefix) || key == _currentUserIdKey || key == _allUsersKey) {
        await prefs.remove(key);
      }
    }
  }
}
