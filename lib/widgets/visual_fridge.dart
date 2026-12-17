import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../models/ingredient.dart';
import '../theme/game_theme.dart';
import '../utils/game_state.dart';

/// Frigiderul vizual: ingredientele selectate apar ca obiecte pe rafturi
/// desenate, iar realizările deblocate devin magneți pe ușă.
///
/// Este doar o prezentare peste starea de selecție existentă: atingerea
/// unui obiect îl scoate din selecție (echivalent cu deselectarea din
/// listă), iar apăsarea lungă pornește modul „gătești cu acesta”.
class VisualFridge extends StatelessWidget {
  /// ID-urile ingredientelor aflate în selecție (în frigider).
  final List<String> selectedIngredientIds;

  /// Apelat când utilizatorul atinge un obiect din frigider (deselectare).
  final ValueChanged<String> onIngredientRemoved;

  /// Apelat la apăsarea lungă pe un obiect (modul „gătește cu acesta”).
  final ValueChanged<String> onCookWithIngredient;

  /// Câte locuri sunt pe un raft și câte rafturi sunt desenate.
  static const int _slotsPerShelf = 6;
  static const int _shelfCount = 3;

  /// Emoji pentru fiecare ingredient din catalog; identity fără potrivire
  /// cade pe emoji-ul generic din [_defaultEmojiFor].
  static const Map<String, String> _emojiById = {
    'egg': '🥚',
    'milk': '🥛',
    'butter': '🧈',
    'cheese': '🧀',
    'yogurt': '🥛',
    'margarine': '🧈',
    'ghee': '🧈',
    'cream': '🥛',
    'evaporated_milk': '🥛',
    'feta': '🧀',
    'mozzarella': '🧀',
    'cheddar': '🧀',
    'sour_cream': '🥛',
    'tomato': '🍅',
    'onion': '🧅',
    'garlic': '🧄',
    'lettuce': '🥬',
    'carrot': '🥕',
    'potato': '🥔',
    'bell_pepper': '🫑',
    'spinach': '🥬',
    'shallot': '🧅',
    'leek': '🥬',
    'sweet_potato': '🍠',
    'parsnip': '🥕',
    'kale': '🥬',
    'swiss_chard': '🥬',
    'cabbage': '🥬',
    'zucchini': '🥒',
    'cucumber': '🥒',
    'chicken': '🍗',
    'beef': '🥩',
    'pork': '🥓',
    'bacon': '🥓',
    'turkey': '🍗',
    'lamb': '🥩',
    'ham': '🍖',
    'flour': '🌾',
    'rice': '🍚',
    'pasta': '🍝',
    'bread': '🍞',
    'corn_starch': '🌾',
    'quinoa': '🌾',
    'couscous': '🌾',
    'olive_oil': '🫒',
    'salt': '🧂',
    'pepper': '🧂',
    'sugar': '🍬',
    'honey': '🍯',
    'vegetable_oil': '🛢️',
    'sunflower_oil': '🛢️',
    'maple_syrup': '🍯',
    'soy_sauce': '🍶',
    'tomato_paste': '🍅',
    'tomato_sauce': '🍅',
    'apple': '🍎',
    'banana': '🍌',
    'lemon': '🍋',
    'orange': '🍊',
    'pear': '🍐',
    'mango': '🥭',
    'lime': '🍋',
    'grapefruit': '🍊',
    'paprika': '🌶️',
    'cinnamon': '🪵',
    'oregano': '🌿',
    'cayenne': '🌶️',
    'chili_powder': '🌶️',
    'thyme': '🌿',
    'basil': '🌿',
    'marjoram': '🌿',
    'nutmeg': '🌰',
    'allspice': '🌰',
    'garlic_powder': '🧄',
    'water': '💧',
    'vinegar': '🍶',
    'baking_powder': '🥄',
    'baking_soda': '🥄',
  };

  /// Emoji implicit pe categorii, pentru ingredientele fără potrivire.
  static const Map<String, String> _emojiByCategory = {
    'dairy': '🥛',
    'vegetables': '🥬',
    'meat': '🍖',
    'grains': '🌾',
    'condiments': '🧂',
    'fruits': '🍎',
    'spices': '🌿',
    'other': '🍽️',
  };

  const VisualFridge({
    super.key,
    required this.selectedIngredientIds,
    required this.onIngredientRemoved,
    required this.onCookWithIngredient,
  });

  /// Returnează emoji-ul pentru un ingredient, cu rezervă pe categorie.
  String _emojiFor(Ingredient ingredient) {
    return _emojiById[ingredient.id] ??
        _emojiByCategory[ingredient.category] ??
        '🍽️';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, GameTheme.orange50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: GameTheme.orange300, width: 3),
          boxShadow: [
            BoxShadow(
              color: GameTheme.orange500.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            _buildMagnetStrip(),
            ...List.generate(_shelfCount, (shelfIndex) {
              return _buildShelf(shelfIndex);
            }),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  /// Ușa cu magneți: fiecare realizare deblocată devine un magnet.
  Widget _buildMagnetStrip() {
    final unlocked = GameState.unlockedAchievements;
    if (unlocked.isEmpty) {
      return const SizedBox(height: 4);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final achievement in unlocked)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Tooltip(
                message: achievement.name,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: achievement.color.withValues(alpha: 0.15),
                    border: Border.all(color: achievement.color, width: 1.5),
                  ),
                  child: Icon(achievement.icon, size: 14, color: achievement.color),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Un raft cu locurile lui; sloturile goale rămân vizibile.
  Widget _buildShelf(int shelfIndex) {
    final totalSlots = _slotsPerShelf * _shelfCount;
    final visibleItems = selectedIngredientIds.take(totalSlots).toList();
    final overflow = selectedIngredientIds.length - totalSlots;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(_slotsPerShelf, (slotIndex) {
            final flatIndex = shelfIndex * _slotsPerShelf + slotIndex;
            if (flatIndex >= visibleItems.length) {
              return _buildEmptySlot();
            }
            final ingredient = SampleData.findIngredientById(
              visibleItems[flatIndex],
            );
            if (ingredient == null) return _buildEmptySlot();
            return _buildFridgeItem(ingredient);
          }),
        ),
        // Raftul propriu-zis: linia orizontală sub obiecte
        Container(
          height: 5,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: GameTheme.orange200,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        if (shelfIndex == _shelfCount - 1 && overflow > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '+$overflow more in the fridge',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: GameTheme.orange700,
              ),
            ),
          ),
      ],
    );
  }

  /// Un obiect din frigider: emoji plus nume scurt.
  Widget _buildFridgeItem(Ingredient ingredient) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Tooltip(
        message: '${ingredient.name} — tap to put back, hold to cook with it',
        child: GestureDetector(
          onTap: () => onIngredientRemoved(ingredient.id),
          onLongPress: () => onCookWithIngredient(ingredient.id),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_emojiFor(ingredient), style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 2),
              SizedBox(
                width: 44,
                child: Text(
                  ingredient.name.split(' ').first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Un loc gol pe raft, care sugerează că mai încape ceva.
  Widget _buildEmptySlot() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: GameTheme.orange100,
            width: 2,
          ),
        ),
      ),
    );
  }

  /// Starea goală sau indicația de folosire, sub rafturi.
  Widget _buildFooter() {
    if (selectedIngredientIds.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 4),
        child: Column(
          children: [
            Icon(Icons.kitchen, size: 28, color: GameTheme.orange300),
            const SizedBox(height: 4),
            Text(
              'Your fridge is hungry',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: GameTheme.orange700,
              ),
            ),
            Text(
              'Add ingredients below to fill it',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        'Tap an item to put it back · hold to cook with it',
        style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
      ),
    );
  }
}
