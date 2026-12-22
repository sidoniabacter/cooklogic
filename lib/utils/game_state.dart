import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sample_data.dart';
import '../theme/game_theme.dart';
import 'game_feedback.dart';

/// Gestionarea stării jocului pentru CookLogic
///
/// Urmărește punctele, nivelul și realizările și oferă recompense asemănătoare
/// jocurilor.
/// Progresul este persistat în SharedPreferences, pe fiecare utilizator
/// autentificat, astfel încât fiecare nume de utilizator își păstrează propriile
/// XP, nivel și insigne.
class GameState {
  /// Multiplicatorul de XP la folosirea substituenților (75% din XP-ul normal)
  static const double substitutionXpMultiplier = 0.75;

  /// Prefixul cheii SharedPreferences pentru progresul fiecărui utilizator
  static const String _progressKeyPrefix = 'game_progress_';

  static int _points = 0;
  static int _level = 1;
  static List<String> _unlockedAchievements = [];
  static List<String> _completedRecipes = [];

  // Moneda decorativă și cosmeticele cumpărate cu ea (persistate)
  static int _coins = 0;
  static List<String> _purchasedItems = [];
  static String _equippedFridgeSkinId = 'skin_classic';
  static String? _equippedHatId;
  static String? _equippedMagnetStyleId;

  /// Setarea de sunet (persistată): chime-urile și tap-urile pot fi puse pe mut
  static bool _soundEnabled = true;

  /// Câștigul de monede la evenimentele care aduc și XP
  static const int coinsPerIngredientSelected = 1;
  static const int coinsPerRecipeCompleted = 10;
  static const int coinsPerAchievement = 25;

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

  /// Utilizatorul al cărui progres este încărcat momentan (null = fără țintă de salvare)
  static String? _currentUserId;

  /// Notifică ascultătorii de fiecare dată când se schimbă nivelul (încărcare, resetare, urcare de nivel)
  static final ValueNotifier<int> levelNotifier = ValueNotifier<int>(1);

  /// Notifică ascultătorii când soldul de monede se schimbă
  static final ValueNotifier<int> coinsNotifier = ValueNotifier<int>(0);

  /// Notifică ascultătorii când se cumpără sau se echipează un cosmetic
  static final ValueNotifier<int> cosmeticsNotifier = ValueNotifier<int>(0);

  /// Notifică ascultătorii când setarea de sunet se schimbă
  static final ValueNotifier<bool> soundNotifier = ValueNotifier<bool>(true);

  // Definițiile realizărilor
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

  /// Resetează starea jocului (pentru teste)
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
    _resetCosmetics();
    _resetSound();
    _scheduleSave();
  }

  /// Readuce setarea de sunet la implicit (pornit)
  static void _resetSound() {
    _soundEnabled = true;
    soundNotifier.value = true;
    GameFeedback.soundEnabled = true;
  }

  /// Readuce monedele și cosmeticele la starea de început
  static void _resetCosmetics() {
    _coins = 0;
    coinsNotifier.value = 0;
    _purchasedItems = [];
    _equippedFridgeSkinId = 'skin_classic';
    _equippedHatId = null;
    _equippedMagnetStyleId = null;
    cosmeticsNotifier.value++;
  }

  /// Încarcă progresul salvat pentru [userId], înlocuind totul în memorie.
  ///
  /// Dacă utilizatorul nu are încă progres salvat, starea pornește de la zero
  /// (0 puncte, nivel 1, nicio realizare deblocată).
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
    _resetCosmetics();
    _resetSound();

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

    // Cheile de monede/cosmetice sunt opționale: salvările vechi se
    // încarcă neschimbate, cu 0 monede și cosmeticele implicite
    _coins = data['coins'] as int? ?? 0;
    coinsNotifier.value = _coins;
    _purchasedItems = List<String>.from(
      data['purchasedItems'] as List? ?? [],
    );
    _equippedFridgeSkinId =
        data['equippedFridgeSkinId'] as String? ?? 'skin_classic';
    _equippedHatId = data['equippedHatId'] as String?;
    _equippedMagnetStyleId = data['equippedMagnetStyleId'] as String?;
    cosmeticsNotifier.value++;

    // Sunetul este opțional în salvările vechi (implicit pornit)
    _soundEnabled = data['soundEnabled'] as bool? ?? true;
    soundNotifier.value = _soundEnabled;
    GameFeedback.soundEnabled = _soundEnabled;
  }

  /// Salvează progresul curent sub ID-ul utilizatorului încărcat.
  ///
  /// Nu face nimic atunci când nu este încărcat niciun progres de utilizator.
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
      'coins': _coins,
      'purchasedItems': _purchasedItems,
      'equippedFridgeSkinId': _equippedFridgeSkinId,
      'equippedHatId': _equippedHatId,
      'equippedMagnetStyleId': _equippedMagnetStyleId,
      'soundEnabled': _soundEnabled,
    };
    await prefs.setString(
      '$_progressKeyPrefix$_currentUserId',

      jsonEncode(data),
    );
  }

  /// Salvare fără a aștepta rezultatul, după fiecare modificare a stării
  static void _scheduleSave() {
    unawaited(saveProgress());
  }

  /// Punctele curente
  static int get points => _points;

  /// Soldul curent de monede
  static int get coins => _coins;

  /// Setarea de sunet curentă
  static bool get soundEnabled => _soundEnabled;

  /// Schimbă setarea de sunet, sincronizează GameFeedback și salvează
  static void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
    soundNotifier.value = enabled;
    GameFeedback.soundEnabled = enabled;
    _scheduleSave();
  }

  /// Adaugă monede (doar sume pozitive) și notifică ascultătorii
  static void addCoins(int amount) {
    if (amount <= 0) return;
    _coins += amount;
    coinsNotifier.value = _coins;
    _scheduleSave();
  }

  /// Încearcă să cheltuie [amount] monede; întoarce false dacă nu ajung
  static bool spendCoins(int amount) {
    if (amount < 0 || _coins < amount) return false;
    _coins -= amount;
    coinsNotifier.value = _coins;
    _scheduleSave();
    return true;
  }

  /// Titlul de bucătar pentru [level], în trepte aliniate cu rangurile
  static String chefTitleFor(int level) {
    if (level >= 30) return 'Head Chef';
    if (level >= 20) return 'Sous Chef';
    if (level >= 10) return 'Line Cook';
    if (level >= 5) return 'Junior Cook';
    return 'Novice Chopper';
  }

  /// Titlul de bucătar al nivelului curent
  static String get chefTitle => chefTitleFor(_level);

  /// Obiectul de magazin cu [id], sau null
  static ShopItem? findShopItem(String id) {
    for (final item in shopItems) {
      if (item.id == id) return item;
    }
    return null;
  }

  /// Adevărat dacă [id] e deținut (skin-ul clasic e deținut mereu)
  static bool isItemPurchased(String id) {
    final item = findShopItem(id);
    if (item != null && item.price == 0) return true;
    return _purchasedItems.contains(id);
  }

  /// Cumpără [id] dacă există, nu e deținut și monedele ajung
  static bool purchaseItem(String id) {
    final item = findShopItem(id);
    if (item == null || isItemPurchased(id)) return false;
    if (!spendCoins(item.price)) return false;

    _purchasedItems.add(id);
    cosmeticsNotifier.value++;
    _scheduleSave();
    return true;
  }

  /// Echipează sau dezechipează [id] (doar obiecte deținute).
  ///
  /// Skin-urile de frigider se schimbă între ele; pălăriile și stilul de
  /// magnet comută între echipat și neechipat.
  static void equipItem(String id) {
    if (!isItemPurchased(id)) return;
    final item = findShopItem(id);
    if (item == null) return;

    switch (item.kind) {
      case CosmeticKind.fridgeSkin:
        _equippedFridgeSkinId = id;
      case CosmeticKind.hat:
        _equippedHatId = _equippedHatId == id ? null : id;
      case CosmeticKind.magnetStyle:
        _equippedMagnetStyleId = _equippedMagnetStyleId == id ? null : id;
    }
    cosmeticsNotifier.value++;
    _scheduleSave();
  }

  /// ID-ul skinului de frigider echipat
  static String get equippedFridgeSkinId => _equippedFridgeSkinId;

  /// Pălăria echipată (null = fără pălărie)
  static String? get equippedHatId => _equippedHatId;

  /// Stilul de magnet echipat (null = stilul implicit)
  static String? get equippedMagnetStyleId => _equippedMagnetStyleId;

  /// Catalogul magazinului: cosmetice cu prețuri fixe.
  ///
  /// Skinul clasic costă 0 și e considerat deținut permanent.
  static const List<ShopItem> shopItems = [
    ShopItem(
      id: 'skin_classic',
      name: 'Classic Fridge',
      description: 'The original orange shelves',
      price: 0,
      kind: CosmeticKind.fridgeSkin,
      icon: Icons.kitchen,
    ),
    ShopItem(
      id: 'skin_mint',
      name: 'Mint Shelf',
      description: 'Fresh mint-green shelves',
      price: 150,
      kind: CosmeticKind.fridgeSkin,
      icon: Icons.kitchen,
    ),
    ShopItem(
      id: 'skin_sky',
      name: 'Sky Blue Shelf',
      description: 'Cool sky-blue shelves',
      price: 200,
      kind: CosmeticKind.fridgeSkin,
      icon: Icons.kitchen,
    ),
    ShopItem(
      id: 'skin_sunset',
      name: 'Sunset Orange Shelf',
      description: 'Warm sunset-orange shelves',
      price: 150,
      kind: CosmeticKind.fridgeSkin,
      icon: Icons.kitchen,
    ),
    ShopItem(
      id: 'skin_tomato',
      name: 'Tomato Red Shelf',
      description: 'Ripe tomato-red shelves',
      price: 200,
      kind: CosmeticKind.fridgeSkin,
      icon: Icons.kitchen,
    ),
    ShopItem(
      id: 'skin_gold',
      name: 'Saffron Gold Shelf',
      description: 'Rich saffron-gold shelves',
      price: 250,
      kind: CosmeticKind.fridgeSkin,
      icon: Icons.kitchen,
    ),
    ShopItem(
      id: 'hat_toque',
      name: 'Chef Toque',
      description: 'A chef hat next to your name',
      price: 250,
      kind: CosmeticKind.hat,
      emoji: '👨‍🍳',
    ),
    ShopItem(
      id: 'hat_gold',
      name: 'Golden Crown',
      description: 'For the head chef only',
      price: 500,
      kind: CosmeticKind.hat,
      emoji: '👑',
    ),
    ShopItem(
      id: 'magnet_star',
      name: 'Star Magnets',
      description: 'Golden achievement magnets',
      price: 120,
      kind: CosmeticKind.magnetStyle,
      icon: Icons.star,
    ),
  ];

  /// Nivelul curent
  static int get level => _level;

  /// XP necesar pentru nivelul următor (1000 * nivel)
  static int get xpForNextLevel => 1000 * _level;

  /// Progresul XP către nivelul următor (de la 0.0 la 1.0)
  static double get xpProgress => (_points % xpForNextLevel) / xpForNextLevel;

  /// Toate realizările deblocate
  static List<Achievement> get unlockedAchievements =>
      _unlockedAchievements.map((id) => achievements[id]!).toList();

  /// Toate realizările blocate
  static List<Achievement> get lockedAchievements =>
      achievements.values.where((a) => !_unlockedAchievements.contains(a.id)).toList();

  /// Verifică realizarea „Ingredient Hunter”
  static void checkIngredientCount(int count) {
    if (!_unlockedAchievements.contains('ten_ingredients') && count >= 10) {
      _unlockAchievement('ten_ingredients');
    }
  }

  /// Adaugă puncte și, posibil, urcă un nivel
  static void addPoints(int points) {
    final levelBefore = _level;
    final rankBefore = GameTheme.paletteFor(_level).name;
    _points += points;

    // Verifică urcarea de nivel
    while (_points >= xpForNextLevel) {
      _points -= xpForNextLevel;
      _level++;
    }
    levelNotifier.value = _level;

    // Feedback sonor și haptic la urcarea de nivel
    if (_level > levelBefore) {
      GameFeedback.levelUp();
    }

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

  /// Verifică dacă o rețetă a fost finalizată anterior
  static bool isRecipeCompleted(String recipeId) {
    return _completedRecipes.contains(recipeId);
  }

  /// Numărul de rețete finalizate
  static int get completedRecipesCount => _completedRecipes.length;

  /// Marchează o rețetă ca finalizată și îi acordă puncte
  static void completeRecipe({
    required String recipeId,
    required double difficulty,
    required int ingredientCount,
    required int prepTimeMinutes,
    required String category,
    required bool isPerfectMatch,
    bool usedSubstitutions = false,
  }) {
    // Acordă puncte o singură dată pentru fiecare rețetă
    if (_completedRecipes.contains(recipeId)) {
      return;
    }

    _completedRecipes.add(recipeId);

    // Puncte de bază pentru finalizarea unei rețete
    int points = 50;

    // Puncte bonus în funcție de dificultate
    points += (difficulty * 20).toInt();

    // Puncte bonus pentru mai multe ingrediente
    points += ingredientCount * 5;

    // Puncte bonus pentru rețete rapide
    if (prepTimeMinutes <= 15) {
      points += 10;
    }

    // Aplică penalizarea de substituție, dacă a fost folosită
    if (usedSubstitutions) {
      points = (points * substitutionXpMultiplier).round();
    }

    addPoints(points);
    addCoins(coinsPerRecipeCompleted);

    // Verifică realizările
    _checkAchievements(
      recipeId: recipeId,
      category: category,
      prepTimeMinutes: prepTimeMinutes,
      difficulty: difficulty,
      isPerfectMatch: isPerfectMatch,
    );
  }

  /// Verifică realizările în funcție de rețeta găsită
  static void _checkAchievements({
    required String recipeId,
    required String category,
    required int prepTimeMinutes,
    required double difficulty,
    required bool isPerfectMatch,
  }) {
    // Realizarea pentru prima rețetă
    if (!_unlockedAchievements.contains('first_recipe')) {
      _unlockAchievement('first_recipe');
    }

    // Realizarea pentru potrivire perfectă
    if (isPerfectMatch && !_unlockedAchievements.contains('perfect_match')) {
      _unlockAchievement('perfect_match');
    }

    // Realizarea pentru cinci rețete
    if (!_unlockedAchievements.contains('five_recipes') && _completedRecipes.length >= 5) {
      _unlockAchievement('five_recipes');
    }

    // Realizarea pentru maestrul micului dejun
    if (!_unlockedAchievements.contains('breakfast_master')) {
      final breakfastCount = _completedRecipes
          .where((id) => _getRecipeCategory(id) == 'breakfast')
          .length;
      if (breakfastCount >= 3) {
        _unlockAchievement('breakfast_master');
      }
    }

    // Realizarea pentru gătit rapid
    if (!_unlockedAchievements.contains('quick_cook')) {
      final quickCount = _completedRecipes.where((id) => _getRecipePrepTime(id) <= 30).length;
      if (quickCount >= 5) {
        _unlockAchievement('quick_cook');
      }
    }

    // Realizarea pentru bucătar avansat
    if (!_unlockedAchievements.contains('advanced_chef') && difficulty >= 4.0) {
      _unlockAchievement('advanced_chef');
    }
  }

  /// Metodă auxiliară pentru categoria rețetei
  static String _getRecipeCategory(String recipeId) {
    final recipe = SampleData.findRecipeById(recipeId);
    return recipe?.category ?? 'other';
  }

  /// Metodă auxiliară pentru timpul de pregătire al rețetei
  static int _getRecipePrepTime(String recipeId) {
    final recipe = SampleData.findRecipeById(recipeId);
    return recipe?.prepTimeMinutes ?? 30;
  }

  /// Deblochează o realizare
  static void _unlockAchievement(String achievementId) {
    if (!_unlockedAchievements.contains(achievementId)) {
      _unlockedAchievements.add(achievementId);

      GameFeedback.achievementUnlocked();
      addPoints(achievements[achievementId]!.points);
      addCoins(coinsPerAchievement);
    }
  }
}

/// Tipul cosmetic: ce parte a interfeței personalizează
enum CosmeticKind { fridgeSkin, hat, magnetStyle }

/// Un obiect cosmetic din magazin: doar decorație, niciodată avantaj
/// de joc. Culorile skinurilor de frigider trăiesc în GameTheme.
class ShopItem {
  final String id;
  final String name;
  final String description;
  final int price;
  final CosmeticKind kind;

  /// Emoji-ul afișat pentru pălării (icoanele de Material nu au chef hat)
  final String? emoji;

  /// Icoana afișată pentru celelalte tipuri de obiecte
  final IconData? icon;

  const ShopItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.kind,
    this.emoji,
    this.icon,
  });
}

/// Modelul unei realizări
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
