import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../data/sample_data.dart';
import '../theme/game_theme.dart';
import '../utils/favorites_storage.dart';
import '../utils/game_feedback.dart';
import '../utils/user_storage.dart';
import '../screens/cook_mode_screen.dart';
import '../widgets/arrow_key_scrolling.dart';
import '../widgets/animations.dart';
import '../widgets/shopping_receipt.dart';

/// Screen for displaying detailed information about a single recipe
///
/// This screen shows the recipe title, description, ingredients, instructions,
/// and highlights which ingredients the user has vs. needs to get.
/// This version has a game-like appearance.
class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final List<String> userIngredientIds;

  final Function(String)? onIngredientAdded;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.userIngredientIds,
    this.onIngredientAdded,
  });

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

/// Clasa _RecipeDetailScreenState encapsulează datele sau comportamentul asociate acestei entități.
class _RecipeDetailScreenState extends State<RecipeDetailScreen>
    with ArrowKeyScrolling<RecipeDetailScreen> {
  // Scroll controller so the arrow keys can move the recipe content
  final ScrollController _scrollController = ScrollController();

  // Track which substitutes the user has selected on this page
  final Set<String> _selectedSubstitutes = {};

  // Favorite state, loaded from the current user's saved favorites
  bool _isFavorite = false;
  String? _currentUserId;
  bool _favoriteLoaded = false;

  // Afișează bonul de cumpărături în loc de chip-uri
  bool _showReceipt = false;

  @override
  /// Inițializează starea widget-ului și resursele necesare.
  void initState() {
    super.initState();

    registerArrowKeyScrolling();

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowDown,
      _scrollController,
    );

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowUp,
      _scrollController,
    );

    _loadFavoriteState();

    // Potrivire perfectă: toate ingredientele rețetei sunt deja selectate
    if (widget.recipe.calculateMatchPercentage(_effectiveUserIngredients) >=
        1.0) {
      GameFeedback.perfectMatch();
    }
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    unregisterArrowKeyScrolling();

    _scrollController.dispose();

    super.dispose();
  }

  /// Loads whether the logged-in user has this recipe favorited
  Future<void> _loadFavoriteState() async {
    final user = await UserStorage.loadCurrentUser();
    if (!mounted) return;
    if (user == null) {
      setState(() => _favoriteLoaded = true);
      return;
    }
    final isFavorite = await FavoritesStorage.isFavorite(
      user.id,
      widget.recipe.id,
    );
    if (!mounted) return;

    setState(() {
      _currentUserId = user.id;
      _isFavorite = isFavorite;
      _favoriteLoaded = true;
    });
  }

  /// Adds or removes the recipe from the current user's favorites
  Future<void> _toggleFavorite() async {
    GameFeedback.tap();
    final userId = _currentUserId;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Log in to save favorites'),
          backgroundColor: GameTheme.orange500,
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    final isFavorite = await FavoritesStorage.toggleFavorite(
      userId,
      widget.recipe.id,
    );
    if (!mounted) return;

    setState(() => _isFavorite = isFavorite);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavorite ? '⭐ Recipe added to favorites!' : 'Recipe removed from favorites',
        ),
        backgroundColor: GameTheme.orange500,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // Get effective user ingredients (original + selected substitutes)
  List<String> get _effectiveUserIngredients {
    final result = List<String>.from(widget.userIngredientIds);

    result.addAll(_selectedSubstitutes);
    return result;
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    // Calculate match percentage with current effective ingredients
    final matchPercentage = widget.recipe.calculateMatchPercentage(_effectiveUserIngredients);
    final matchPercentageInt = (matchPercentage * 100).toInt();

    // Get available and missing ingredients with current effective ingredients
    final availableIngredients = widget.recipe.getAvailableIngredients(
      _effectiveUserIngredients,
      SampleData.ingredients,
    );
    final missingIngredients = widget.recipe.getMissingIngredients(
      _effectiveUserIngredients,
      SampleData.ingredients,
    );

    // Get all ingredients for this recipe with their status
    final allRecipeIngredients = widget.recipe.requiredIngredientIds.map((id) {
      final ingredient = SampleData.findIngredientById(id);
      final hasIngredient = _effectiveUserIngredients.contains(id);
      return (ingredient: ingredient, hasIngredient: hasIngredient);
    }).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.recipe.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Bookmark button: saves/removes the recipe in the user's favorites
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
              ),
              child: _favoriteLoaded
                  ? PopOnChange(
                      // Iconul "sare" la fiecare comutare a favoritului
                      trigger: _isFavorite ? 1 : 0,
                      child: Icon(
                        _isFavorite ? Icons.bookmark : Icons.bookmark_border,
                        color: Colors.orange.shade700,
                        size: 24,
                      ),
                    )
                  : const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with image and stats
            Container(
              padding: const EdgeInsets.only(
                top: 80,
                bottom: 16,
                left: 16,
                right: 16,
              ),
              decoration: BoxDecoration(
                gradient: GameTheme.headerGradient,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: GameTheme.orange500.withValues(alpha: 0.5),
                    blurRadius: 12,
                    spreadRadius: 4,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recipe image placeholder
                  Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: GameTheme.orange200,
                        width: 4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: GameTheme.orange500.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        Icons.restaurant,
                        size: 80,
                        color: GameTheme.colorScheme.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  // Recipe title and category
                  Text(
                    widget.recipe.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black26,
                          offset: Offset(2, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getCategoryIcon(widget.recipe.category),
                          size: 16,
                          color: GameTheme.orange500,
                        ),

                        const SizedBox(width: 6),

                        Text(
                          widget.recipe.category,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: GameTheme.orange800,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  // Stats row
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildStatItem(
                          context,
                          Icons.percent,
                          '$matchPercentageInt%',
                          'Match',
                          matchPercentage >= 0.9
                              ? Colors.green
                              : matchPercentage >= 0.7
                              ? Colors.orange
                              : Colors.red,
                        ),

                        _buildStatItem(
                          context,
                          Icons.timer,
                          '${widget.recipe.prepTimeMinutes} min',
                          'Time',
                          Colors.blue,
                        ),

                        _buildStatItem(
                          context,
                          Icons.restaurant,
                          '${widget.recipe.servings}',
                          'Serves',
                          Colors.purple,
                        ),

                        _buildStatItem(
                          context,
                          Icons.star,
                          widget.recipe.difficulty.toStringAsFixed(1),
                          'Difficulty',
                          Colors.amber,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Content card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  _buildSectionHeader('📝 Description'),

                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: GameTheme.orange100),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      widget.recipe.description,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Ingredients section
                  _buildSectionHeader('🛒 Ingredients'),

                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: GameTheme.orange100),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Summary
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.green.shade200,
                                ),
                              ),
                              child: Text(
                                '✅ ${availableIngredients.length} available',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),
                            if (missingIngredients.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade50,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.red.shade200,
                                  ),
                                ),
                                child: Text(
                                  '➕ ${missingIngredients.length} needed',
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 12),
                        // Ingredients list
                        ...allRecipeIngredients.map((item) {
                          final ingredient = item.ingredient;
                          final hasIngredient = item.hasIngredient;

                          // Check if this ingredient was added as a substitute
                          final isSubstitute = _selectedSubstitutes.contains(ingredient?.id);
                          final displayName = isSubstitute
                              ? '${ingredient?.name} (substituted)'
                              : ingredient?.name ?? 'Unknown';
                          final quantity = ingredient == null
                              ? null
                              : widget.recipe.ingredientQuantities[ingredient.id];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: hasIngredient ? Colors.green.shade50 : Colors.red.shade50,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: hasIngredient
                                      ? Colors.green.shade200
                                      : Colors.red.shade200,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    hasIngredient
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: hasIngredient ? Colors.green : Colors.red,
                                    size: 20,
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: quantity == null
                                        ? Text(
                                            displayName,
                                            style: TextStyle(
                                              fontSize: 16,
                                              decoration: hasIngredient
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                              color: hasIngredient
                                                  ? Colors.green.shade700
                                                  : Colors.red.shade700,
                                              fontWeight: hasIngredient ? FontWeight.bold : null,
                                            ),
                                          )
                                        : Text.rich(
                                            TextSpan(
                                              text: '$displayName ',
                                              style: TextStyle(
                                                fontSize: 16,
                                                decoration: hasIngredient
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                                color: hasIngredient
                                                    ? Colors.green.shade700
                                                    : Colors.red.shade700,
                                                fontWeight: hasIngredient ? FontWeight.bold : null,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text: '— $quantity',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.normal,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                  if (ingredient?.category != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: GameTheme.orange50,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        ingredient!.category!,
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.orange.shade700,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),

                  // Missing ingredients section (if any)
                  if (missingIngredients.isNotEmpty) ...[
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(child: _buildSectionHeader('🛍️ Shopping List')),
                        IconButton(
                          tooltip: _showReceipt ? 'Show chips' : 'Show receipt',
                          icon: Icon(
                            _showReceipt ? Icons.view_list : Icons.receipt_long,
                            color: GameTheme.orange700,
                          ),
                          onPressed: () {
                            GameFeedback.tap();
                            setState(() => _showReceipt = !_showReceipt);
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Builder(
                      builder: (context) {
                        final missingWithSubs = widget.recipe.getMissingIngredientsWithSubstitutes(
                          _effectiveUserIngredients,
                          SampleData.ingredients,
                        );

                        // Vizualizare bon de casă: lista simplă de cumpărături
                        if (_showReceipt) {
                          return ShoppingReceipt(
                            recipeTitle: widget.recipe.title,
                            missingIngredients: missingIngredients,
                            quantities: widget.recipe.ingredientQuantities,
                          );
                        }

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'You need to buy these ingredients:',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red.shade700,
                                ),
                              ),

                              const SizedBox(height: 12),
                              ...missingIngredients.map((ingredient) {
                                final substitutes = missingWithSubs[ingredient] ?? [];

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Chip(
                                        label: Text(
                                          widget.recipe.ingredientQuantities[ingredient.id] == null
                                              ? ingredient.name
                                              : '${ingredient.name} — ${widget.recipe.ingredientQuantities[ingredient.id]}',
                                        ),
                                        backgroundColor: Colors.red.shade50,
                                        labelStyle: TextStyle(
                                          color: Colors.red.shade700,
                                        ),
                                        avatar: Icon(
                                          Icons.shopping_cart,
                                          size: 16,
                                          color: Colors.red.shade700,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                      ),
                                      if (substitutes.isNotEmpty) ...[
                                        const SizedBox(height: 10),

                                        Padding(
                                          padding: const EdgeInsets.only(left: 8),
                                          child: Wrap(
                                            spacing: 8,
                                            runSpacing: 8,
                                            children: [
                                              Text(
                                                'Can substitute: ',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                              ...substitutes.map((sub) {
                                                return FilterChip(
                                                  label: Text(
                                                    sub.name,
                                                    style: const TextStyle(fontSize: 12),
                                                  ),
                                                  backgroundColor: GameTheme.orange50,
                                                  selectedColor: GameTheme.orange500,
                                                  checkmarkColor: Colors.white,
                                                  labelStyle: const TextStyle(
                                                    color: Colors.black87,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(16),
                                                  ),
                                                  selected: _selectedSubstitutes.contains(sub.id),
                                                  onSelected: (selected) {
                                                    setState(() {
                                                      if (selected) {
                                                        _selectedSubstitutes.add(sub.id);
                                                        // Also notify parent if needed
                                                        if (widget.onIngredientAdded != null) {
                                                          widget.onIngredientAdded!(sub.id);
                                                        }
                                                      } else {
                                                        _selectedSubstitutes.remove(sub.id);
                                                      }
                                                    });
                                                  },
                                                );
                                              }),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      },
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Instructions section
                  _buildSectionHeader('👨‍🍳 Instructions'),

                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: GameTheme.orange100),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      _getModifiedInstructions(),
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
      floatingActionButton: PressableScale(
        child: FloatingActionButton.extended(
          icon: const Icon(Icons.emoji_food_beverage),
          label: const Text('Start Cooking!'),
          onPressed: () {
            GameFeedback.tap();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CookModeScreen(
                  title: widget.recipe.title,
                  instructions: _getModifiedInstructions(),
                ),
              ),
            );
          },
          backgroundColor: GameTheme.orange500,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  /// Gets modified instructions based on selected substitutes
  String _getModifiedInstructions() {
    String instructions = widget.recipe.instructions;

    // Replace butter with selected fat substitute
    if (_selectedSubstitutes.contains('margarine')) {
      instructions = instructions.replaceAll('butter', 'margarine');
    } else if (_selectedSubstitutes.contains('vegetable_oil')) {
      instructions = instructions.replaceAll('butter', 'vegetable oil');
    } else if (_selectedSubstitutes.contains('coconut_oil')) {
      instructions = instructions.replaceAll('butter', 'coconut oil');
    }

    // Replace sugar with selected sweetener substitute
    if (_selectedSubstitutes.contains('honey')) {
      instructions = instructions.replaceAll('sugar', 'honey');
    } else if (_selectedSubstitutes.contains('brown_sugar')) {
      instructions = instructions.replaceAll('sugar', 'brown sugar');
    }

    // Replace milk with selected liquid substitute
    if (_selectedSubstitutes.contains('almond_milk')) {
      instructions = instructions.replaceAll('milk', 'almond milk');
    } else if (_selectedSubstitutes.contains('soy_milk')) {
      instructions = instructions.replaceAll('milk', 'soy milk');
    } else if (_selectedSubstitutes.contains('oat_milk')) {
      instructions = instructions.replaceAll('milk', 'oat milk');
    }

    return instructions;
  }

  /// Builds a section header
  Widget _buildSectionHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  /// Builds a stat item widget for the header
  Widget _buildStatItem(
    BuildContext context,
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, size: 24, color: color),

        const SizedBox(height: 4),

        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),

        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  /// Gets icon for category
  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'breakfast':
        return Icons.egg;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      case 'dessert':
        return Icons.icecream;
      case 'drinks':
        return Icons.local_drink;
      default:
        return Icons.restaurant;
    }
  }
}
