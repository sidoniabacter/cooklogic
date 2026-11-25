import 'package:material_ui/material_ui.dart';

import 'screens/ingredients_screen.dart';
import 'screens/recipes_screen.dart';
import 'start_page.dart';
import 'theme/game_theme.dart';
import 'widgets/game_header.dart';

/// Main entry point for the CookLogic application
///
/// CookLogic is a recipe app that helps users find recipes they can make
/// with the ingredients they have on hand. This version has a game-like theme!
void main() {
  runApp(const CookLogicApp());
}

/// The root widget for the CookLogic application
class CookLogicApp extends StatelessWidget {
  const CookLogicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CookLogic - The Recipe Game',
      debugShowCheckedModeBanner: false,
      theme: GameTheme.themeData,
      // Define named routes
      routes: {
        '/': (context) => const StartPage(),
        '/ingredients': (context) => const IngredientsPage(),
      },
      initialRoute: '/',
    );
  }
}

/// Main page that manages the state of selected ingredients
/// and coordinates between the ingredients and recipes screens
class IngredientsPage extends StatefulWidget {
  const IngredientsPage({super.key});

  @override
  State<IngredientsPage> createState() => _IngredientsPageState();
}

class _IngredientsPageState extends State<IngredientsPage> {
  // State for selected ingredient IDs
  List<String> _selectedIngredientIds = [];

  // Current screen index (0 = ingredients, 1 = recipes)
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          _currentIndex == 0
              ? 'Collect Ingredients'
              : 'Discover Recipes (${_selectedIngredientIds.length})',
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Game header
          GameHeader(selectedIngredientCount: _selectedIngredientIds.length),

          // Main content
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                // Ingredients screen
                IngredientsScreen(
                  selectedIngredientIds: _selectedIngredientIds,
                  onIngredientsChanged: (selectedIds) {
                    setState(() {
                      _selectedIngredientIds = selectedIds;
                    });
                  },
                ),
                // Recipes screen
                RecipesScreen(
                  selectedIngredientIds: _selectedIngredientIds,
                  onIngredientAdded: (ingredientId) {
                    setState(() {
                      if (!_selectedIngredientIds.contains(ingredientId)) {
                        _selectedIngredientIds.add(ingredientId);
                      }
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0 && _selectedIngredientIds.isNotEmpty
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.search),
              label: const Text('Find Recipes'),
              onPressed: () {
                setState(() {
                  _currentIndex = 1;
                });
              },
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          // Don't allow switching to recipes if no ingredients selected
          if (index == 1 && _selectedIngredientIds.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('⚠️ Select at least one ingredient first!'),
                duration: Duration(seconds: 2),
                backgroundColor: Colors.orange,
              ),
            );
            return;
          }
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.kitchen),
            label: 'Ingredients',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Recipes',
          ),
        ],
      ),
    );
  }
}
