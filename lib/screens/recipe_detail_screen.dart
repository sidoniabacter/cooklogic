import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../data/sample_data.dart';
import '../theme/game_theme.dart';
import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/content_localization.dart';
import '../utils/favorites_storage.dart';
import '../utils/game_feedback.dart';
import '../utils/recipe_instructions.dart';
import '../utils/user_storage.dart';
import '../screens/cook_mode_screen.dart';
import '../widgets/arrow_key_scrolling.dart';
import '../widgets/animations.dart';
import '../widgets/shopping_receipt.dart';

/// Ecran pentru afișarea informațiilor detaliate despre o singură rețetă
///
/// Ecranul arată titlul, descrierea, ingredientele și instrucțiunile rețetei,
/// evidențiind care ingrediente are utilizatorul și care îi lipsesc.
/// Această versiune are un aspect de joc.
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
    with ArrowKeyScrolling<RecipeDetailScreen>,
    LocalizationRefreshMixin<RecipeDetailScreen> {
  // Controller de derulare pentru navigarea conținutului rețetei cu săgețile
  final ScrollController _scrollController = ScrollController();

  // Urmărește substituenții selectați de utilizator pe această pagină
  final Set<String> _selectedSubstitutes = {};

  // Starea de favorit, încărcată din favoritele salvate ale utilizatorului curent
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
    if (widget.recipe.calculateMatchPercentage(_effectiveUserIngredients) >= 1.0) {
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

  /// Încarcă dacă utilizatorul autentificat a marcat rețeta ca favorită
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

  /// Adaugă sau elimină rețeta din favoritele utilizatorului curent
  Future<void> _toggleFavorite() async {
    GameFeedback.tap();
    final userId = _currentUserId;
    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Log in to save favorites')),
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
          isFavorite ? tr('⭐ Recipe added to favorites!') : tr('Recipe removed from favorites'),
        ),
        backgroundColor: GameTheme.orange500,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // Obține ingredientele efective ale utilizatorului (originale + substituenți selectați)
  List<String> get _effectiveUserIngredients {
    final result = List<String>.from(widget.userIngredientIds);

    result.addAll(_selectedSubstitutes);
    return result;
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    // Calculează procentul de potrivire cu ingredientele efective curente
    final matchPercentage = widget.recipe.calculateMatchPercentage(_effectiveUserIngredients);
    final matchPercentageInt = (matchPercentage * 100).toInt();

    // Obține ingredientele disponibile și lipsă cu ingredientele efective curente
    final availableIngredients = widget.recipe.getAvailableIngredients(
      _effectiveUserIngredients,
      SampleData.ingredients,
    );
    final missingIngredients = widget.recipe.getMissingIngredients(
      _effectiveUserIngredients,
      SampleData.ingredients,
    );

    // Obține toate ingredientele rețetei, cu starea fiecăruia
    final allRecipeIngredients = widget.recipe.requiredIngredientIds.map((id) {
      final ingredient = SampleData.findIngredientById(id);
      final hasIngredient = _effectiveUserIngredients.contains(id);
      return (ingredient: ingredient, hasIngredient: hasIngredient);
    }).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(trRecipeTitle(widget.recipe)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // Butonul de marcare: salvează/elimină rețeta din favoritele utilizatorului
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
            // Antet cu imagine și statistici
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
                  // Loc rezervat pentru imaginea rețetei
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
                  // Titlul și categoria rețetei
                  Text(
                    trRecipeTitle(widget.recipe),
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
                  // Insignă de categorie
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
                          tr(widget.recipe.category),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: GameTheme.orange800,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  // Rând de statistici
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
                          tr('Match'),
                          matchPercentage >= 0.9
                              ? Colors.green
                              : matchPercentage >= 0.7
                              ? Colors.orange
                              : Colors.red,
                        ),

                        _buildStatItem(
                          context,
                          Icons.timer,
                          tr('{minutes} min', {
                            'minutes': widget.recipe.prepTimeMinutes,
                          }),
                          tr('Time'),
                          Colors.blue,
                        ),

                        _buildStatItem(
                          context,
                          Icons.restaurant,
                          '${widget.recipe.servings}',
                          tr('Serves'),
                          Colors.purple,
                        ),

                        _buildStatItem(
                          context,
                          Icons.star,
                          widget.recipe.difficulty.toStringAsFixed(1),
                          tr('Difficulty'),
                          Colors.amber,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Card de conținut
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Descriere
                  _buildSectionHeader(tr('📝 Description')),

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
                      trRecipeDescription(widget.recipe),
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        height: 1.5,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Secțiunea de ingrediente
                  _buildSectionHeader(tr('🛒 Ingredients')),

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
                        // Rezumat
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
                                tr('✅ {count} available', {'count': availableIngredients.length}),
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
                                  tr('➕ {count} needed', {'count': missingIngredients.length}),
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
                        // Lista de ingrediente
                        ...allRecipeIngredients.map((item) {
                          final ingredient = item.ingredient;
                          final hasIngredient = item.hasIngredient;

                          // Verifică dacă ingredientul a fost adăugat ca substitut
                          final isSubstitute = _selectedSubstitutes.contains(ingredient?.id);
                          final baseName = ingredient == null
                              ? tr('Unknown')
                              : trIngredientName(ingredient);
                          final displayName = isSubstitute
                              ? tr('{name} (substituted)', {
                                  'name': baseName,
                                })
                              : baseName;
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
                                                  text: '— ${trQuantity(quantity)}',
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
                                        tr(ingredient!.category!),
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

                  // Secțiunea de ingrediente lipsă (dacă există)
                  if (missingIngredients.isNotEmpty) ...[
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(child: _buildSectionHeader(tr('🛍️ Shopping List'))),
                        IconButton(
                          tooltip: _showReceipt ? tr('Show chips') : tr('Show receipt'),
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
                            recipeTitle: trRecipeTitle(widget.recipe),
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
                                tr('You need to buy these ingredients:'),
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
                                              ? trIngredientName(ingredient)
                                              : '${trIngredientName(ingredient)} — ${trQuantity(widget.recipe.ingredientQuantities[ingredient.id]!)}',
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
                                                tr('Can substitute: '),
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                              ...substitutes.map((sub) {
                                                return FilterChip(
                                                  label: Text(
                                                    trIngredientName(sub),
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
                                                        // Notifică și părintele, dacă e nevoie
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

                  // Secțiunea de instrucțiuni
                  _buildSectionHeader(tr('👨‍🍳 Instructions')),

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
          label: Text(tr('Start Cooking!')),
          onPressed: () {
            GameFeedback.tap();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CookModeScreen(
                  title: widget.recipe.title,
                  instructions: widget.recipe.instructions,
                  recipe: widget.recipe,
                  selectedSubstitutes: _selectedSubstitutes,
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

  /// Obține instrucțiunile modificate în funcție de substituenții selectați.
  ///
  /// Întoarce instrucțiunile de afișare cu substituenții selectați aplicați.
  String _getModifiedInstructions() {
    return localizedRecipeInstructions(widget.recipe, _selectedSubstitutes);
  }

  /// Construiește un antet de secțiune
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

  /// Construiește un widget de statistică pentru antet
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

  /// Obține icoana pentru categorie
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
