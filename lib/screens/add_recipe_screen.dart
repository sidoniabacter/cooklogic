import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../models/recipe.dart';
import '../theme/game_theme.dart';
import '../models/ingredient.dart';
import '../data/sample_data.dart';
import '../utils/app_localization.dart';
import '../utils/content_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/game_state.dart';
import '../utils/recipe_storage.dart';
import '../widgets/arrow_key_scrolling.dart';

/// Screen for users to add a new recipe
///
/// Allows users to create custom recipes with their own ingredients
class AddRecipeScreen extends StatefulWidget {
  final String userId;

  const AddRecipeScreen({super.key, required this.userId});

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

/// Clasa _AddRecipeScreenState encapsulează datele sau comportamentul asociate acestei entități.
class _AddRecipeScreenState extends State<AddRecipeScreen> with ArrowKeyScrolling<AddRecipeScreen>,
    LocalizationRefreshMixin<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();

  // Scroll controller so the arrow keys can move the form when no text
  // field holds the cursor
  final ScrollController _scrollController = ScrollController();

  // Form controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _instructionsController = TextEditingController();
  final _prepTimeController = TextEditingController();
  final _servingsController = TextEditingController();

  // Ingredient selection
  final List<IngredientItem> _ingredientItems = [];

  // Recipe metadata
  String _selectedCategory = 'breakfast';
  double _difficulty = 1.0;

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
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    unregisterArrowKeyScrolling();

    _scrollController.dispose();

    _titleController.dispose();

    _descriptionController.dispose();

    _instructionsController.dispose();

    _prepTimeController.dispose();

    _servingsController.dispose();
    super.dispose();
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Add New Recipe')),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _submitRecipe,
          ),
        ],
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: tr('Recipe Title'),
                  hintText: tr('e.g., My Famous Pasta'),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return tr('Please enter a title');
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: tr('Description'),
                  hintText: tr('Brief description of your recipe'),
                  border: const OutlineInputBorder(),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return tr('Please enter a description');
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Ingredients section
              Text(
                tr('Ingredients'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              // Add ingredient button
              ElevatedButton.icon(
                onPressed: _addIngredientItem,
                icon: const Icon(Icons.add),
                label: Text(tr('Add Ingredient')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: GameTheme.orange500,
                  foregroundColor: Colors.white,
                ),
              ),

              const SizedBox(height: 8),

              // Ingredients list
              ..._ingredientItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;

                return _buildIngredientItem(index, item);
              }),

              if (_ingredientItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    tr('No ingredients added yet'),
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),

              const SizedBox(height: 16),

              // Instructions
              TextFormField(
                controller: _instructionsController,
                decoration: InputDecoration(
                  labelText: tr('Instructions'),
                  hintText: tr('Step-by-step cooking instructions'),
                  border: const OutlineInputBorder(),
                ),
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return tr('Please enter instructions');
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // Recipe metadata
              Text(
                tr('Recipe Details'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              // Row for prep time and servings
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _prepTimeController,
                      decoration: InputDecoration(
                        labelText: tr('Prep Time (minutes)'),
                        hintText: tr('e.g., 30'),
                        border: const OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return tr('Please enter prep time');
                        }
                        final num = int.tryParse(value);
                        if (num == null || num <= 0) {
                          return tr('Please enter a valid number');
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: TextFormField(
                      controller: _servingsController,
                      decoration: InputDecoration(
                        labelText: tr('Servings'),
                        hintText: tr('e.g., 4'),
                        border: const OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return tr('Please enter servings');
                        }
                        final num = int.tryParse(value);
                        if (num == null || num <= 0) {
                          return tr('Please enter a valid number');
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Category
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: InputDecoration(
                  labelText: tr('Category'),
                  border: const OutlineInputBorder(),
                ),
                items: SampleData.getRecipeCategories().map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(tr(category)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value!);
                },
              ),

              const SizedBox(height: 16),

              // Difficulty
              Text(
                tr('Difficulty: {difficulty}', {'difficulty': _difficulty.toStringAsFixed(1)}),
                style: const TextStyle(fontSize: 16),
              ),

              Slider(
                value: _difficulty,
                min: 1.0,
                max: 5.0,
                divisions: 4,
                label: _difficulty.toStringAsFixed(1),
                onChanged: (value) {
                  setState(() => _difficulty = value);
                },
              ),

              const SizedBox(height: 24),

              // Submit button
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _submitRecipe,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(
                    tr('Save Recipe'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Adds a new ingredient item to the list
  void _addIngredientItem() {
    setState(() {
      _ingredientItems.add(IngredientItem());
    });
  }

  /// Removes an ingredient item from the list
  void _removeIngredientItem(int index) {
    setState(() {
      _ingredientItems.removeAt(index);
    });
  }

  /// Updates an ingredient item
  void _updateIngredientItem(int index, IngredientItem item) {
    setState(() {
      _ingredientItems[index] = item;
    });
  }

  /// Common quantity units offered in the ingredient form
  static const _quantityUnits = [
    'pieces',
    'tsp',
    'tbsp',
    'cup',
    'ml',
    'l',
    'g',
    'kg',
    'pinch',
    'clove',
    'slice',
    'to taste',
  ];

  /// Builds a single ingredient item widget
  Widget _buildIngredientItem(int index, IngredientItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                // Remove button
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeIngredientItem(index),
                ),

                const SizedBox(width: 12),

                // Ingredient name
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    initialValue: item.name,
                    decoration: InputDecoration(
                      labelText: tr('Ingredient'),
                      hintText: tr('e.g., Tomato'),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _updateIngredientItem(
                        index,
                        item.copyWith(name: value),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 12),

                // Category dropdown
                Expanded(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    initialValue: item.category,
                    decoration: InputDecoration(
                      labelText: tr('Category'),
                      border: const OutlineInputBorder(),
                    ),
                    items: SampleData.getIngredientCategories().map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(tr(category)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      _updateIngredientItem(
                        index,
                        item.copyWith(category: value),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                const SizedBox(width: 48),

                const SizedBox(width: 12),
                // Quantity amount
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    initialValue: item.amount,
                    decoration: InputDecoration(
                      labelText: tr('Amount'),
                      hintText: tr('e.g., 2 or 1/3'),
                      border: const OutlineInputBorder(),
                    ),
                    // Full keyboard so a phone user can type the "/" in
                    // fractions like 1/3 or 1 1/3
                    keyboardType: TextInputType.text,
                    validator: validateQuantityAmount,
                    onChanged: (value) {
                      _updateIngredientItem(
                        index,
                        item.copyWith(amount: value),
                      );
                    },
                  ),
                ),

                const SizedBox(width: 12),
                // Quantity unit
                Expanded(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    initialValue: item.unit,
                    decoration: InputDecoration(
                      labelText: tr('Unit'),
                      border: const OutlineInputBorder(),
                    ),
                    items: _quantityUnits.map((unit) {
                      return DropdownMenuItem(
                        value: unit,
                        child: Text(tr(unit)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      _updateIngredientItem(
                        index,
                        item.copyWith(unit: value),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Submits the recipe
  Future<void> _submitRecipe() async {
    if (!_formKey.currentState!.validate()) return;

    if (_ingredientItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Please add at least one ingredient')),
          backgroundColor: GameTheme.orange500,
        ),
      );
      return;
    }

    // Collect all ingredients
    final ingredientIds = <String>[];
    final ingredientQuantities = <String, String>{};
    final newIngredients = <Ingredient>[];
    for (final item in _ingredientItems) {
      if (item.name.trim().isEmpty) continue;

      // Check whether this will be a brand-new ingredient so it can be
      // persisted along with the recipe
      final existing = SampleData.findSimilarIngredient(item.name.trim());

      // Add ingredient (automatically handles duplicates)
      final ingredient = SampleData.addIngredient(
        item.name.trim(),
        item.category ?? 'other',
      );
      ingredientIds.add(ingredient.id);
      final quantity = item.quantity;
      if (quantity != null) ingredientQuantities[ingredient.id] = quantity;
      if (existing == null) newIngredients.add(ingredient);
    }

    // Create new recipe
    final newRecipe = Recipe(
      id: const Uuid().v4(),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      requiredIngredientIds: ingredientIds,
      ingredientQuantities: ingredientQuantities,
      instructions: _instructionsController.text.trim(),
      prepTimeMinutes: int.parse(_prepTimeController.text.trim()),
      servings: int.parse(_servingsController.text.trim()),
      category: _selectedCategory,
      difficulty: _difficulty,
    );

    // Add to SampleData
    SampleData.addRecipe(newRecipe);

    // Persist the contribution so it survives an app restart
    await RecipeStorage.saveRecipe(newRecipe);
    for (final ingredient in newIngredients) {
      await RecipeStorage.saveIngredient(ingredient);
    }

    // Award XP for contributing (same once-per-recipe rule as finding one;
    // counts toward achievements like First Recipe Found)
    GameState.completeRecipe(
      recipeId: newRecipe.id,
      difficulty: newRecipe.difficulty,
      ingredientCount: newRecipe.requiredIngredientIds.length,
      prepTimeMinutes: newRecipe.prepTimeMinutes,
      category: newRecipe.category,
      isPerfectMatch: false,
    );

    // Show success message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('✅ Recipe "{title}" saved!', {
              'title': trRecipeTitle(newRecipe),
            }),
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );

      // Navigate back to profile
      Navigator.pop(context, newRecipe);
    }
  }
}

/// Formats accepted in the amount box: a plain number (2, 0.5, 0,5),
/// a fraction (1/3), or a mixed number (1 1/3)
final RegExp _amountPattern = RegExp(r'^(\d+([.,]\d+)?|\d+/\d+|\d+ \d+/\d+)$');

/// Validator for the recipe form's amount box. Empty is allowed (an
/// ingredient may have no quantity); anything typed must be a number,
/// a fraction, or a mixed number, and a fraction's denominator cannot be 0.
String? validateQuantityAmount(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return null;
  if (_amountPattern.firstMatch(text) == null) {
    return tr('Use a number like 2, a fraction like 1/3, or a mixed amount like 1 1/3');
  }
  final fraction = RegExp(r'(\d+)/(\d+)').firstMatch(text);
  if (fraction != null && int.parse(fraction.group(2)!) == 0) {
    return tr('A fraction cannot have 0 below the line (like 1/0)');
  }
  return null;
}

/// Helper class for ingredient items in the form
class IngredientItem {
  String name;
  String? category;
  String amount; // Quantity amount as typed by the user, e.g. "2"
  String unit; // Quantity unit, e.g. "tbsp"; "to taste" needs no amount

  IngredientItem({this.name = '', this.category, this.amount = '', this.unit = 'pieces'});

  /// Builds the quantity string for this item, or null when none was entered
  String? get quantity {
    if (unit == 'to taste') return 'to taste';
    final trimmedAmount = amount.trim();
    if (trimmedAmount.isEmpty) return null;
    return '$trimmedAmount $unit';
  }

  IngredientItem copyWith({String? name, String? category, String? amount, String? unit}) {
    return IngredientItem(
      name: name ?? this.name,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
    );
  }
}
