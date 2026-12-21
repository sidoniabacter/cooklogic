import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../models/ingredient.dart';
import '../theme/game_theme.dart';
import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/content_localization.dart';
import '../utils/game_feedback.dart';
import '../utils/game_state.dart';
import '../widgets/arrow_key_scrolling.dart';
import '../widgets/animations.dart';
import '../widgets/visual_fridge.dart';

/// Screen for selecting ingredients that the user has available
///
/// This screen allows users to browse and select ingredients from a categorized list.
/// Selected ingredients are used to find matching recipes.
/// This version has a game-like appearance with animations and visual feedback.
class IngredientsScreen extends StatefulWidget {
  final List<String> selectedIngredientIds;

  final Function(List<String>) onIngredientsChanged;

  /// Apelat la apăsarea lungă pe un obiect din frigiderul vizual:
  /// comută pe ecranul de rețete în modul „gătește cu acest ingredient”.
  final ValueChanged<String> onCookWithIngredient;

  /// Whether this tab is the selected one. Screens in the IndexedStack stay
  /// alive while hidden and must not react to arrow keys then.
  final bool isActive;

  const IngredientsScreen({
    super.key,
    required this.selectedIngredientIds,
    required this.onIngredientsChanged,
    required this.onCookWithIngredient,
    this.isActive = true,
  });

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

/// Clasa _IngredientsScreenState encapsulează datele sau comportamentul asociate acestei entități.
class _IngredientsScreenState extends State<IngredientsScreen>
    with ArrowKeyScrolling<IngredientsScreen>, LocalizationRefreshMixin<IngredientsScreen> {
  late List<String> _selectedIngredientIds;
  String _searchQuery = '';
  String? _selectedCategory;
  final ScrollController _scrollController = ScrollController();
  final ScrollController _categoryScrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();

  // Animation controllers
  final Map<String, bool> _animateIngredient = {};

  @override
  /// Inițializează starea widget-ului și resursele necesare.
  void initState() {
    super.initState();
    _selectedIngredientIds = List.from(widget.selectedIngredientIds);

    registerArrowKeyScrolling();

    bindInputFocusNode(_searchFocusNode);

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowRight,
      _categoryScrollController,
      step: 120,
    );

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowLeft,
      _categoryScrollController,
      step: 120,
    );

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowDown,
      _scrollController,
      step: 150,
    );

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowUp,
      _scrollController,
      step: 150,
    );
  }

  @override
  /// Reacționează la modificarea proprietăților widget-ului.
  void didUpdateWidget(IngredientsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    arrowKeysActive = widget.isActive;
    if (oldWidget.selectedIngredientIds != widget.selectedIngredientIds) {
      setState(() {
        _selectedIngredientIds = List.from(widget.selectedIngredientIds);
      });
    }
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    unregisterArrowKeyScrolling();

    unbindInputFocusNode();

    _searchFocusNode.dispose();

    _scrollController.dispose();

    _categoryScrollController.dispose();

    super.dispose();
  }

  /// Scrolls the category chip bar horizontally for mouse wheel input
  ///
  /// Vertical wheel movement over the bar is converted into horizontal
  /// scrolling so the bar can be reached without dragging sideways. The
  /// event is claimed through the PointerSignalResolver so the outer
  /// ingredient list does not also scroll. When the bar has nothing to
  /// scroll (all chips fit) the event is left for the outer list.
  void _handleCategoryPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || event.scrollDelta.dy == 0) return;
    final controller = _categoryScrollController;
    if (!controller.hasClients) return;
    if (controller.position.maxScrollExtent <= 0) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (signal) {
      _scrollCategoryBar((signal as PointerScrollEvent).scrollDelta.dy);
    });
  }

  void _scrollCategoryBar(double delta) {
    final controller = _categoryScrollController;
    if (!controller.hasClients) return;
    final target = (controller.offset + delta).clamp(
      0.0,
      controller.position.maxScrollExtent,
    );

    controller.animateTo(
      target,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
    );
  }

  /// Toggles an ingredient in the selection
  void _toggleIngredient(String ingredientId) {
    GameFeedback.tap();
    setState(() {
      // Track animation
      _animateIngredient[ingredientId] = true;

      if (_selectedIngredientIds.contains(ingredientId)) {
        _selectedIngredientIds.remove(ingredientId);
      } else {
        _selectedIngredientIds.add(ingredientId);
        // O monedă pentru fiecare ingredient nou pus în frigider
        GameState.addCoins(GameState.coinsPerIngredientSelected);
      }

      // Update game state
      GameState.checkIngredientCount(_selectedIngredientIds.length);

      widget.onIngredientsChanged(_selectedIngredientIds);

      // Remove animation after it completes
      Future.delayed(const Duration(milliseconds: 500), () {
        _animateIngredient[ingredientId] = false;
      });
    });
  }

  /// Filters ingredients based on search query and category
  List<Ingredient> _getFilteredIngredients() {
    var ingredients = SampleData.ingredients;

    // Filter by category if selected
    if (_selectedCategory != null) {
      ingredients = ingredients
          .where((ingredient) => ingredient.category == _selectedCategory)
          .toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      ingredients = ingredients
          .where(
            (ingredient) =>
                ingredient.name.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                trIngredientName(ingredient).toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                ingredient.id.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ),
          )
          .toList();
    }

    return ingredients;
  }

  /// Gets the count of selected ingredients
  int get _selectedCount => _selectedIngredientIds.length;

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    final filteredIngredients = _getFilteredIngredients();
    final categories = SampleData.getIngredientCategories();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        trackVisibility: true,
        interactive: true,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    // Frigiderul vizual: oglinda selecției pe rafturi
                    VisualFridge(
                      selectedIngredientIds: _selectedIngredientIds,
                      onIngredientRemoved: _toggleIngredient,
                      onCookWithIngredient: widget.onCookWithIngredient,
                    ),

                    // Search bar with game style
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: GameTheme.orange50,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: GameTheme.orange200,
                            width: 2,
                          ),
                        ),
                        child: TextField(
                          focusNode: _searchFocusNode,
                          onTap: onInputFieldTapped,
                          onTapOutside: onInputFieldTapOutside,
                          decoration: InputDecoration(
                            labelText: tr('🔍 Search ingredients'),
                            hintText: tr('e.g., Egg, Tomato, Chicken'),
                            prefixIcon: Icon(
                              Icons.search,
                              color: Colors.orange.shade700,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            suffixIcon: _searchQuery.isNotEmpty
                                ? IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      color: Colors.orange.shade700,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _searchQuery = '';
                                      });
                                    },
                                  )
                                : null,
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                      ),
                    ),

                    // Category filter chips with game style
                    if (categories.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Listener(
                          onPointerSignal: _handleCategoryPointerSignal,
                          child: SingleChildScrollView(
                            controller: _categoryScrollController,
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                // All category
                                Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.all_inclusive, size: 16),

                                        const SizedBox(width: 4),

                                        Text(tr('All')),
                                      ],
                                    ),
                                    selected: _selectedCategory == null,
                                    onSelected: (selected) {
                                      setState(() {
                                        _selectedCategory = selected ? null : null;
                                      });
                                    },
                                    backgroundColor: GameTheme.orange50,
                                    selectedColor: GameTheme.orange500,
                                    checkmarkColor: Colors.white,
                                    labelStyle: const TextStyle(
                                      color: Colors.black87,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                                // Other categories
                                ...categories.map(
                                  (category) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      label: Text(tr(category)),
                                      selected: _selectedCategory == category,
                                      onSelected: (selected) {
                                        setState(() {
                                          _selectedCategory = selected ? category : null;
                                        });
                                      },
                                      backgroundColor: GameTheme.orange50,
                                      selectedColor: GameTheme.orange500,
                                      checkmarkColor: Colors.white,
                                      labelStyle: const TextStyle(
                                        color: Colors.black87,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],

                    // Selected count with game style
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: GameTheme.buttonGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: GameTheme.orange500.withValues(alpha: 0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.kitchen,
                              color: Colors.white,
                              size: 20,
                            ),

                            const SizedBox(width: 8),

                            Expanded(
                              child: Text(
                                _selectedCount == 0
                                    ? tr('Collect ingredients to unlock recipes!')
                                    : tr('🎉 {count} ingredients selected!', {
                                        'count': _selectedCount,
                                      }),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final ingredient = filteredIngredients[index];
                    final isSelected = _selectedIngredientIds.contains(
                      ingredient.id,
                    );
                    final isAnimating = _animateIngredient[ingredient.id] ?? false;

                    // Cardul alunecă în listă cu o întârziere eșalonată
                    return StaggeredEntrance(
                      index: index,
                      child: AnimatedScale(
                        duration: const Duration(milliseconds: 300),
                        scale: isAnimating ? 1.05 : 1.0,
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          elevation: isSelected ? 4 : 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected
                                  ? GameTheme.colorScheme.primary
                                  : GameTheme.orange100,
                              width: isSelected ? 3 : 1,
                            ),
                          ),
                          color: isSelected ? GameTheme.orange50 : Colors.white,
                          child: ListTile(
                            leading: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? GameTheme.colorScheme.primary
                                    : GameTheme.orange100,
                              ),
                              child: Icon(
                                isSelected ? Icons.check : Icons.add,
                                color: isSelected ? Colors.white : GameTheme.orange500,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              trIngredientName(ingredient),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isSelected ? GameTheme.orange800 : Colors.black87,
                              ),
                            ),
                            subtitle: ingredient.category != null
                                ? Text(
                                    tr(ingredient.category!),
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  )
                                : null,
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: GameTheme.orange400,
                            ),
                            onTap: () => _toggleIngredient(ingredient.id),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    );
                  }, childCount: filteredIngredients.length),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
