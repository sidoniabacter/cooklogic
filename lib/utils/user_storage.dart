import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/user.dart';

/// Service for storing and retrieving users using SharedPreferences
///
/// Provides local storage for user data without requiring a backend
class UserStorage {
  static const String _currentUserIdKey = 'current_user_id';
  static const String _usersKeyPrefix = 'user_';
  static const String _allUsersKey = 'all_users';

  /// Saves a user to storage
  static Future<void> saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = jsonEncode(user.toJson());
    await prefs.setString('$_usersKeyPrefix${user.id}', userJson);
  }

  /// Saves a user and marks them as logged in
  ///
  /// Registers the user in the all-users list (so the profile button finds
  /// them) and stores their ID as the current user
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

  /// Loads a user by ID
  static Future<User?> loadUser(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('$_usersKeyPrefix$userId');
    if (userJson == null) return null;
    return User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
  }

  /// Saves the current user ID
  static Future<void> saveCurrentUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserIdKey, userId);
  }

  /// Loads the current user ID
  static Future<String?> loadCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserIdKey);
  }

  /// Loads the current user
  static Future<User?> loadCurrentUser() async {
    final userId = await loadCurrentUserId();
    if (userId == null) return null;
    return loadUser(userId);
  }

  /// Clears the current user
  static Future<void> clearCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserIdKey);
  }

  /// Saves all users at once
  static Future<void> saveAllUsers(List<User> users) async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = users.map((u) => jsonEncode(u.toJson())).toList();
    await prefs.setStringList(_allUsersKey, usersJson);
  }

  /// Loads all users
  static Future<List<User>> loadAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final usersJson = prefs.getStringList(_allUsersKey) ?? [];
    return usersJson
        .map((json) => User.fromJson(jsonDecode(json) as Map<String, dynamic>))
        .toList();
  }

  /// Gets all users (alias for loadAllUsers)
  static Future<List<User>> getAllUsers() async => loadAllUsers();

  /// Deletes a user by ID
  static Future<void> deleteUser(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_usersKeyPrefix$userId');
    
    // Remove from all users list if present
    final allUsers = await loadAllUsers();
    final filteredUsers = allUsers.where((u) => u.id != userId).toList();
    await saveAllUsers(filteredUsers);
    
    // If this was the current user, clear it
    final currentUserId = await loadCurrentUserId();
    if (currentUserId == userId) {
      await clearCurrentUser();
    }
  }

  /// Clears all user data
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
