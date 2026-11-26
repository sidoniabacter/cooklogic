import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../models/user.dart';
import '../data/sample_data.dart';
import '../utils/user_storage.dart';
import 'add_recipe_screen.dart';
import 'recipe_detail_screen.dart';

/// Profile screen showing user's contributed recipes
///
/// Displays all recipes added by the current user
class ProfileScreen extends StatefulWidget {
  final User user;

  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late User _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
  }

  @override
  Widget build(BuildContext context) {
    // Get user's recipes
    final userRecipes = SampleData.recipes
        .where((recipe) => _currentUser.recipeIds.contains(recipe.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${_currentUser.name} - Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: Column(
        children: [
          // Profile header
          _buildProfileHeader(userRecipes.length),
          
          // Recipes list
          Expanded(
            child: userRecipes.isEmpty
                ? _buildEmptyState()
                : _buildRecipesList(userRecipes),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddRecipe(),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Builds the profile header with user info
  Widget _buildProfileHeader(int recipeCount) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade400, Colors.orange.shade200],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          const Icon(Icons.person, size: 60, color: Colors.white),
          const SizedBox(height: 10),
          Text(
            _currentUser.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Recipes contributed: $recipeCount',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the empty state when user has no recipes
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.restaurant_menu, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          const Text(
            'You haven\'t added any recipes yet',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 10),
          Text(
            'Tap the + button to add your first recipe!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the list of user's recipes
  Widget _buildRecipesList(List<Recipe> recipes) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return _buildRecipeCard(recipe);
      },
    );
  }

  /// Builds a card for a user's recipe
  Widget _buildRecipeCard(Recipe recipe) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _navigateToRecipeDetail(recipe),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      recipe.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Chip(
                    label: Text(recipe.category),
                    backgroundColor: Colors.orange.shade100,
                    labelStyle: const TextStyle(color: Colors.orange),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                recipe.description,
                style: TextStyle(color: Colors.grey.shade600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildInfoChip(Icons.access_time, '${recipe.prepTimeMinutes} min'),
                  const SizedBox(width: 8),
                  _buildInfoChip(Icons.restaurant, '${recipe.servings} servings'),
                  const SizedBox(width: 8),
                  _buildInfoChip(Icons.star, 'Difficulty: ${recipe.difficulty.toStringAsFixed(1)}'),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Ingredients: ${recipe.requiredIngredientIds.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds an information chip
  Widget _buildInfoChip(IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 16, color: Colors.orange),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: Colors.orange.shade50,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  /// Navigates to add recipe screen
  Future<void> _navigateToAddRecipe() async {
    final newRecipe = await Navigator.push<Recipe>(
      context,
      MaterialPageRoute(
        builder: (context) => AddRecipeScreen(userId: _currentUser.id),
      ),
    );

    if (newRecipe != null) {
      // Add recipe ID to user
      _currentUser = _currentUser.copyWith(
        recipeIds: [..._currentUser.recipeIds, newRecipe.id],
      );
      
      // Save updated user
      await UserStorage.saveUser(_currentUser);
      
      if (mounted) {
        setState(() {}); // Refresh the screen
      }
    }
  }

  /// Navigates to recipe detail screen
  void _navigateToRecipeDetail(Recipe recipe) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailScreen(
          recipe: recipe,
          userIngredientIds: [],
        ),
      ),
    );
  }

  /// Logs out the user
  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Clear current user and navigate back to login
      await UserStorage.deleteUser(_currentUser.id);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }
}
