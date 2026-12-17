import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sample_data.dart';
import '../theme/game_theme.dart';

/// Game state manager for CookLogic
///
/// Tracks points, level, achievements, and provides game-like rewards.
/// Progress is persisted to SharedPreferences per logged-in user, so each
/// username keeps its own XP, level and badges.
class GameState {
  /// XP multiplier when using substitutions (75% of normal XP)
  static const double substitutionXpMultiplier = 0.75;

  /// SharedPreferences key prefix for per-user game progress
  static const String _progressKeyPrefix = 'game_progress_';

  static int _points = 0;
  static int _level = 1;
  static List<String> _unlockedAchievements = [];
  static List<String> _completedRecipes = [];

  /// Rankul anunțat prin banner în sesiunea curentă (null = fără banner).
  /// Nu se persistă: bannerul apare doar la schimbarea de rang din sesiune.
  static String? _announcedRank;

  /// Zilele de activitate, ca chei 'yyyy-MM-dd' (persistat)
  static List<String> _activeDays = [];

  /// Ziua ultimei activități (persistat)
  static String? _lastActiveDay;

  /// Șirul curent de zile consecutive (persistat)
  static int _streakCount = 0;

  /// Cel mai lung șir de zile consecutive (persistat)
  static int _bestStreak = 0;

  /// The user whose progress is currently loaded (null = no save target)
  static String? _currentUserId;

  /// Notifies listeners whenever the level changes (load, reset, level-up)
  static final ValueNotifier<int> levelNotifier = ValueNotifier<int>(1);

  // Achievement definitions
  static final Map<String, Achievement> achievements = {
    'first_recipe': Achievement(
      id: 'first_recipe',
      name: 'First Recipe Found',
      description: 'Find your first matching recipe',
      points: 50,
      icon: Icons.star,
      color: Colors.amber,
    ),
    'perfect_match': Achievement(
      id: 'perfect_match',
      name: 'Perfect Match',
      description: 'Find a recipe with 100% ingredient match',
      points: 100,
      icon: Icons.emoji_events,
      color: GameTheme.orange500,
    ),
    'five_recipes': Achievement(
      id: 'five_recipes',
      name: 'Recipe Collector',
      description: 'Find 5 different recipes',
      points: 200,
      icon: Icons.menu_book,
      color: Colors.blue,
    ),
    'ten_ingredients': Achievement(
      id: 'ten_ingredients',
      name: 'Ingredient Hunter',
      description: 'Select 10 different ingredients',
      points: 150,
      icon: Icons.shopping_basket,
      color: Colors.green,
    ),
    'breakfast_master': Achievement(
      id: 'breakfast_master',
      name: 'Breakfast Master',
      description: 'Find 3 breakfast recipes',
      points: 100,
      icon: Icons.egg,
      color: GameTheme.yellow500,
    ),
    'quick_cook': Achievement(
      id: 'quick_cook',
      name: 'Quick Cook',
      description: 'Find 5 recipes under 30 minutes',
      points: 100,
      icon: Icons.timer,
      color: Colors.purple,
    ),
    'advanced_chef': Achievement(
      id: 'advanced_chef',
      name: 'Advanced Chef',
      description: 'Find a recipe with difficulty 4.0+',
      points: 150,
      icon: Icons.emoji_food_beverage,
      color: GameTheme.accentColor,
    ),
  };

  /// Reset game state (for testing)
  static void reset() {
    _points = 0;
    _level = 1;
    levelNotifier.value = _level;
    _unlockedAchievements = [];
    _completedRecipes = [];
    _announcedRank = null;
    _activeDays = [];
    _lastActiveDay = null;
    _streakCount = 0;
    _bestStreak = 0;

    _scheduleSave();
  }

  /// Loads the saved progress for [userId], replacing everything in memory.
  ///
  /// If the user has no saved progress yet, the state starts fresh
  /// (0 points, level 1, no achievements).
  static Future<void> loadProgress(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString('$_progressKeyPrefix$userId');

    _currentUserId = userId;
    _points = 0;
    _level = 1;
    _unlockedAchievements = [];
    _completedRecipes = [];
    _announcedRank = null;
    _activeDays = [];
    _lastActiveDay = null;
    _streakCount = 0;
    _bestStreak = 0;

    if (json == null) return;
    final data = jsonDecode(json) as Map<String, dynamic>;
    _points = data['points'] as int? ?? 0;
    _level = data['level'] as int? ?? 1;
    levelNotifier.value = _level;
    _unlockedAchievements = List<String>.from(
      data['unlockedAchievements'] as List? ?? [],
    );
    _completedRecipes = List<String>.from(
      data['completedRecipes'] as List? ?? [],
    );
    _activeDays = List<String>.from(data['activeDays'] as List? ?? []);
    _lastActiveDay = data['lastActiveDay'] as String?;
    _streakCount = data['streakCount'] as int? ?? 0;
    _bestStreak = data['bestStreak'] as int? ?? 0;
  }

  /// Saves the current progress under the loaded user's ID.
  ///
  /// Does nothing when no user progress is loaded.
  static Future<void> saveProgress() async {
    if (_currentUserId == null) return;
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'points': _points,
      'level': _level,
      'unlockedAchievements': _unlockedAchievements,
      'completedRecipes': _completedRecipes,
      'activeDays': _activeDays,
      'lastActiveDay': _lastActiveDay,
      'streakCount': _streakCount,
      'bestStreak': _bestStreak,
    };
    await prefs.setString(
      '$_progressKeyPrefix$_currentUserId',

      jsonEncode(data),
    );
  }

  /// Fire-and-forget save after every state mutation
  static void _scheduleSave() {
    unawaited(saveProgress());
  }

  /// Get current points
  static int get points => _points;

  /// Get current level
  static int get level => _level;

  /// Get XP needed for next level (1000 * level)
  static int get xpForNextLevel => 1000 * _level;

  /// Get XP progress towards next level (0.0 to 1.0)
  static double get xpProgress => (_points % xpForNextLevel) / xpForNextLevel;

  /// Get all unlocked achievements
  static List<Achievement> get unlockedAchievements =>
      _unlockedAchievements.map((id) => achievements[id]!).toList();

  /// Get all locked achievements
  static List<Achievement> get lockedAchievements =>
      achievements.values.where((a) => !_unlockedAchievements.contains(a.id)).toList();

  /// Check for ingredient hunter achievement
  static void checkIngredientCount(int count) {
    if (!_unlockedAchievements.contains('ten_ingredients') && count >= 10) {
      _unlockAchievement('ten_ingredients');
    }
  }

  /// Add points and potentially level up
  static void addPoints(int points) {
    final rankBefore = GameTheme.paletteFor(_level).name;
    _points += points;

    // Check for level up
    while (_points >= xpForNextLevel) {
      _points -= xpForNextLevel;
      _level++;
    }
    levelNotifier.value = _level;

    // Când nivelul trece într-un rang nou de bucătărie, se pregătește
    // bannerul „bucătărie nouă deblocată” (vizibil doar în această sesiune)
    final rankAfter = GameTheme.paletteFor(_level).name;
    if (rankAfter != rankBefore) {
      _announcedRank = rankAfter;
    }

    _scheduleSave();
  }

  /// Rankul anunțat momentan prin banner (null = niciunul)
  static String? get announcedRank => _announcedRank;

  /// Numărul de zile consecutive de activitate
  static int get streakCount => _streakCount;

  /// Cel mai lung șir de zile consecutive
  static int get bestStreak => _bestStreak;

  /// Zilele în care utilizatorul a fost activ ('yyyy-MM-dd')
  static List<String> get activeDays => List.unmodifiable(_activeDays);

  /// Marchează activitatea pentru ziua [today] (implicit azi).
  ///
  /// Apelat o dată pe zi la încărcarea progresului: ziua aceeași nu se
  /// numără de două ori, o zi consecutive prelungește șirul, iar o pauză
  /// îl resetează la 1.
  static void recordDailyActivity({DateTime? today}) {
    final now = today ?? DateTime.now();
    final dayKey = _dateKey(now);

    if (_lastActiveDay == dayKey) return;

    if (_lastActiveDay != null) {
      final lastDate = DateTime.parse(_lastActiveDay!);
      final yesterday = _dateKey(now.subtract(const Duration(days: 1)));
      _streakCount = _dateKey(lastDate) == yesterday ? _streakCount + 1 : 1;
    } else {
      _streakCount = 1;
    }

    _lastActiveDay = dayKey;
    if (!_activeDays.contains(dayKey)) {
      _activeDays.add(dayKey);
    }
    if (_streakCount > _bestStreak) {
      _bestStreak = _streakCount;
    }

    _scheduleSave();
  }

  /// Cheie de zi 'yyyy-MM-dd' pentru stocarea și compararea zilelor
  static String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  /// Check if a recipe has been completed before
  static bool isRecipeCompleted(String recipeId) {
    return _completedRecipes.contains(recipeId);
  }

  /// Get completed recipes count
  static int get completedRecipesCount => _completedRecipes.length;

  /// Mark a recipe as completed and award points
  static void completeRecipe({
    required String recipeId,
    required double difficulty,
    required int ingredientCount,
    required int prepTimeMinutes,
    required String category,
    required bool isPerfectMatch,
    bool usedSubstitutions = false,
  }) {
    // Only award points once per recipe
    if (_completedRecipes.contains(recipeId)) {
      return;
    }

    _completedRecipes.add(recipeId);

    // Base points for completing a recipe
    int points = 50;

    // Bonus points based on difficulty
    points += (difficulty * 20).toInt();

    // Bonus points for more ingredients
    points += ingredientCount * 5;

    // Bonus points for quick recipes
    if (prepTimeMinutes <= 15) {
      points += 10;
    }

    // Apply substitution penalty if used
    if (usedSubstitutions) {
      points = (points * substitutionXpMultiplier).round();
    }

    addPoints(points);

    // Check for achievements
    _checkAchievements(
      recipeId: recipeId,
      category: category,
      prepTimeMinutes: prepTimeMinutes,
      difficulty: difficulty,
      isPerfectMatch: isPerfectMatch,
    );
  }

  /// Check for achievements based on the recipe found
  static void _checkAchievements({
    required String recipeId,
    required String category,
    required int prepTimeMinutes,
    required double difficulty,
    required bool isPerfectMatch,
  }) {
    // First recipe achievement
    if (!_unlockedAchievements.contains('first_recipe')) {
      _unlockAchievement('first_recipe');
    }

    // Perfect match achievement
    if (isPerfectMatch && !_unlockedAchievements.contains('perfect_match')) {
      _unlockAchievement('perfect_match');
    }

    // Five recipes achievement
    if (!_unlockedAchievements.contains('five_recipes') && _completedRecipes.length >= 5) {
      _unlockAchievement('five_recipes');
    }

    // Breakfast master achievement
    if (!_unlockedAchievements.contains('breakfast_master')) {
      final breakfastCount = _completedRecipes
          .where((id) => _getRecipeCategory(id) == 'breakfast')
          .length;
      if (breakfastCount >= 3) {
        _unlockAchievement('breakfast_master');
      }
    }

    // Quick cook achievement
    if (!_unlockedAchievements.contains('quick_cook')) {
      final quickCount = _completedRecipes.where((id) => _getRecipePrepTime(id) <= 30).length;
      if (quickCount >= 5) {
        _unlockAchievement('quick_cook');
      }
    }

    // Advanced chef achievement
    if (!_unlockedAchievements.contains('advanced_chef') && difficulty >= 4.0) {
      _unlockAchievement('advanced_chef');
    }
  }

  /// Helper to get recipe category
  static String _getRecipeCategory(String recipeId) {
    final recipe = SampleData.findRecipeById(recipeId);
    return recipe?.category ?? 'other';
  }

  /// Helper to get recipe prep time
  static int _getRecipePrepTime(String recipeId) {
    final recipe = SampleData.findRecipeById(recipeId);
    return recipe?.prepTimeMinutes ?? 30;
  }

  /// Unlock an achievement
  static void _unlockAchievement(String achievementId) {
    if (!_unlockedAchievements.contains(achievementId)) {
      _unlockedAchievements.add(achievementId);

      addPoints(achievements[achievementId]!.points);
    }
  }
}

/// Achievement model
class Achievement {
  final String id;
  final String name;
  final String description;
  final int points;
  final IconData icon;
  final Color color;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.points,
    required this.icon,
    required this.color,
  });
}
