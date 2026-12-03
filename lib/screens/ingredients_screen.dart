import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../models/ingredient.dart';
import '../theme/game_theme.dart';
import '../utils/game_state.dart';

/// Screen for selecting ingredients that the user has available
///
/// This screen allows users to browse and select ingredients from a categorized list.
/// Selected ingredients are used to find matching recipes.
/// This version has a game-like appearance with animations and visual feedback.
class IngredientsScreen extends StatefulWidget {
  final List<String> selectedIngredientIds;
  final Function(List<String>) onIngredientsChanged;

  const IngredientsScreen({
    super.key,
    required this.selectedIngredientIds,
    required this.onIngredientsChanged,
  });

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  late List<String> _selectedIngredientIds;
  String _searchQuery = '';
  String? _selectedCategory;
  final ScrollController _scrollController = ScrollController();
  final ScrollController _categoryScrollController = ScrollController();
  final FocusNode _screenFocusNode = FocusNode();

  // Animation controllers
  final Map<String, bool> _animateIngredient = {};

  @override
  void initState() {
    super.initState();
    _selectedIngredientIds = List.from(widget.selectedIngredientIds);
    // Take focus once shown so arrow keys reach the screen handler
    // without the user having to click anywhere first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _screenFocusNode.requestFocus();
      }
    });
  }

  @override
  void didUpdateWidget(IngredientsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIngredientIds != widget.selectedIngredientIds) {
      setState(() {
        _selectedIngredientIds = List.from(widget.selectedIngredientIds);
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _categoryScrollController.dispose();
    _screenFocusNode.dispose();
    super.dispose();
  }

  /// Scrolls the category chip bar horizontally for mouse wheel input
  ///
  /// Vertical wheel movement over the bar is converted into horizontal
  /// scrolling so the bar can be reached without dragging sideways.
  void _handleCategoryPointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent && event.scrollDelta.dy != 0) {
      _scrollCategoryBar(event.scrollDelta.dy);
    }
  }

  /// Scrolls the category chip bar horizontally for arrow key input
  ///
  /// Handled at screen level so the arrows work without clicking the bar
  /// first. Up/Down mirror Left/Right so both axis conventions work.
  void _handleCategoryKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return;
    // Leave arrow keys to the cursor while the user types in the search box.
    if (FocusManager.instance.primaryFocus?.context?.findAncestorStateOfType<EditableTextState>() !=
        null) {
      return;
    }
    final key = event.logicalKey;
    double? delta;
    if (key == LogicalKeyboardKey.arrowRight || key == LogicalKeyboardKey.arrowDown) {
      delta = 120;
    } else if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.arrowUp) {
      delta = -120;
    }
    if (delta != null) {
      _scrollCategoryBar(delta);
    }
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
    setState(() {
      // Track animation
      _animateIngredient[ingredientId] = true;

      if (_selectedIngredientIds.contains(ingredientId)) {
        _selectedIngredientIds.remove(ingredientId);
      } else {
        _selectedIngredientIds.add(ingredientId);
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
  Widget build(BuildContext context) {
    final filteredIngredients = _getFilteredIngredients();
    final categories = SampleData.getIngredientCategories();

    return KeyboardListener(
      focusNode: _screenFocusNode,
      onKeyEvent: _handleCategoryKeyEvent,
      child: Container(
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
                      // Search bar with game style
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.orange.shade200,
                              width: 2,
                            ),
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                              labelText: '🔍 Search ingredients',
                              hintText: 'e.g., Egg, Tomato, Chicken',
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
                                      label: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.all_inclusive, size: 16),
                                          SizedBox(width: 4),
                                          Text('All'),
                                        ],
                                      ),
                                      selected: _selectedCategory == null,
                                      onSelected: (selected) {
                                        setState(() {
                                          _selectedCategory = selected ? null : null;
                                        });
                                      },
                                      backgroundColor: Colors.orange.shade50,
                                      selectedColor: Colors.orange,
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
                                        label: Text(category),
                                        selected: _selectedCategory == category,
                                        onSelected: (selected) {
                                          setState(() {
                                            _selectedCategory = selected ? category : null;
                                          });
                                        },
                                        backgroundColor: Colors.orange.shade50,
                                        selectedColor: Colors.orange,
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
                                color: Colors.orange.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.kitchen,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _selectedCount == 0
                                    ? 'Collect ingredients to unlock recipes!'
                                    : '🎉 $_selectedCount ingredients selected!',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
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

                      return AnimatedScale(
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
                                  : Colors.orange.shade100,
                              width: isSelected ? 3 : 1,
                            ),
                          ),
                          color: isSelected ? Colors.orange.shade50 : Colors.white,
                          child: ListTile(
                            leading: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? GameTheme.colorScheme.primary
                                    : Colors.orange.shade100,
                              ),
                              child: Icon(
                                isSelected ? Icons.check : Icons.add,
                                color: isSelected ? Colors.white : Colors.orange,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              ingredient.name,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.orange.shade800 : Colors.black87,
                              ),
                            ),
                            subtitle: ingredient.category != null
                                ? Text(
                                    ingredient.category!,
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 12,
                                    ),
                                  )
                                : null,
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Colors.orange.shade400,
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
                      );
                    }, childCount: filteredIngredients.length),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
