import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../theme/game_theme.dart';
import '../models/user.dart';
import '../data/sample_data.dart';
import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/content_localization.dart';
import '../utils/favorites_storage.dart';
import '../utils/user_storage.dart';
import '../widgets/arrow_key_scrolling.dart';
import 'add_recipe_screen.dart';
import 'recipe_detail_screen.dart';

/// Ecranul de profil care afișează rețetele contribuite de utilizator
///
/// Afișează toate rețetele adăugate de utilizatorul curent
class ProfileScreen extends StatefulWidget {
  final User user;

  const ProfileScreen({super.key, required this.user});

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<ProfileScreen> createState() => _ProfileScreenState();
}

/// Clasa _ProfileScreenState encapsulează datele sau comportamentul asociate acestei entități.
class _ProfileScreenState extends State<ProfileScreen>
    with ArrowKeyScrolling<ProfileScreen>, LocalizationRefreshMixin<ProfileScreen> {
  late User _currentUser;
  List<Recipe> _favoriteRecipes = [];

  // Controller de derulare pentru navigarea conținutului cu tastele săgeată
  final ScrollController _scrollController = ScrollController();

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
    _currentUser = widget.user;

    _loadFavorites();
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    unregisterArrowKeyScrolling();

    _scrollController.dispose();
    super.dispose();
  }

  /// Încarcă rețetele favoritare ale utilizatorului din lista de favorite salvată
  Future<void> _loadFavorites() async {
    final favoriteIds = await FavoritesStorage.getFavorites(_currentUser.id);
    if (!mounted) return;

    setState(() {
      _favoriteRecipes = SampleData.recipes
          .where((recipe) => favoriteIds.contains(recipe.id))
          .toList();
    });
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    // Obține rețetele utilizatorului
    final userRecipes = SampleData.recipes
        .where((recipe) => _currentUser.recipeIds.contains(recipe.id))
        .toList();

    return PopScope(
      canPop: Navigator.of(context).canPop(),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _backToRecipes();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(tr('{name} - Profile', {'name': _currentUser.name})),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _backToRecipes,
            tooltip: tr('Back to recipes'),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _logout,
            ),
          ],
        ),
        body: Column(
          children: [
            // Antetul profilului
            _buildProfileHeader(userRecipes.length),

            // Lista de rețete și favorite
            Expanded(
              child: userRecipes.isEmpty && _favoriteRecipes.isEmpty
                  ? _buildEmptyState()
                  : _buildContent(userRecipes),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _navigateToAddRecipe(),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  /// Construiește antetul profilului cu informațiile utilizatorului
  Widget _buildProfileHeader(int recipeCount) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [GameTheme.orange400, GameTheme.orange200],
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
            tr('Recipes contributed: {count}', {'count': recipeCount}),
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Construiește starea goală când utilizatorul nu are rețete
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.restaurant_menu, size: 80, color: Colors.grey),

          const SizedBox(height: 20),

          Text(
            tr('You haven\'t added any recipes yet'),
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),

          const SizedBox(height: 10),

          Text(
            tr('Tap the + button to add your first recipe!'),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  /// Construiește lista combinată de rețete și favorite ale utilizatorului
  Widget _buildContent(List<Recipe> userRecipes) {
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader(tr('My Recipes'), userRecipes.length),
        if (userRecipes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              tr('No contributed recipes yet'),
              style: TextStyle(color: Colors.grey.shade600),
            ),
          )
        else
          ...userRecipes.map(_buildRecipeCard),

        const SizedBox(height: 8),

        _buildSectionHeader(tr('Favorites'), _favoriteRecipes.length),
        if (_favoriteRecipes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              tr('Bookmark a recipe to save it here'),
              style: TextStyle(color: Colors.grey.shade600),
            ),
          )
        else
          ..._favoriteRecipes.map(_buildFavoriteCard),
      ],
    );
  }

  /// Construiește un titlu de secțiune cu numărul de elemente
  Widget _buildSectionHeader(String title, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        tr('{title} ({count})', {'title': title, 'count': count}),
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  /// Construiește un card compact pentru o rețetă favorită
  Widget _buildFavoriteCard(Recipe recipe) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _navigateToRecipeDetail(recipe),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(Icons.bookmark, size: 20, color: Colors.orange.shade700),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  trRecipeTitle(recipe),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              Chip(
                label: Text(tr(recipe.category)),
                backgroundColor: GameTheme.orange100,
                labelStyle: TextStyle(color: GameTheme.orange500),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construiește un card pentru o rețetă a utilizatorului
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
                      trRecipeTitle(recipe),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  Chip(
                    label: Text(tr(recipe.category)),
                    backgroundColor: GameTheme.orange100,
                    labelStyle: TextStyle(color: GameTheme.orange500),
                  ),

                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    color: Colors.red,
                    tooltip: tr('Remove from my profile'),
                    onPressed: () => _deleteRecipe(recipe),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                trRecipeDescription(recipe),
                style: TextStyle(color: Colors.grey.shade600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildInfoChip(
                    Icons.access_time,
                    tr('{count} min', {'count': recipe.prepTimeMinutes}),
                  ),

                  _buildInfoChip(
                    Icons.restaurant,
                    tr('{count} servings', {'count': recipe.servings}),
                  ),

                  _buildInfoChip(
                    Icons.star,
                    tr('Difficulty: {difficulty}', {
                      'difficulty': recipe.difficulty.toStringAsFixed(1),
                    }),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                tr('Ingredients: {count}', {'count': recipe.requiredIngredientIds.length}),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construiește un chip informativ
  Widget _buildInfoChip(IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 16, color: GameTheme.orange500),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: GameTheme.orange50,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }

  /// Navighează la ecranul de adăugare a unei rețete
  Future<void> _navigateToAddRecipe() async {
    // Limită strictă: un utilizator poate contribui cu cel mult 5 rețete
    if (_currentUser.recipeIds.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr('You can contribute up to 5 recipes. Delete one from your profile first.'),
          ),
          duration: Duration(seconds: 2),
          backgroundColor: GameTheme.orange500,
        ),
      );
      return;
    }

    final newRecipe = await Navigator.push<Recipe>(
      context,

      MaterialPageRoute(
        builder: (context) => AddRecipeScreen(userId: _currentUser.id),
      ),
    );

    if (newRecipe != null) {
      // Adaugă ID-ul rețetei la utilizator
      _currentUser = _currentUser.copyWith(
        recipeIds: [..._currentUser.recipeIds, newRecipe.id],
      );

      // Salvează utilizatorul actualizat
      await UserStorage.loginUser(_currentUser);

      if (mounted) {
        setState(() {}); // Reîmprospătează ecranul
      }
    }
  }

  /// Navighează la ecranul de detalii al rețetei, reîncărcând favoritele la
  /// întoarcere (utilizatorul poate adăuga sau șterge un favorit acolo)
  Future<void> _navigateToRecipeDetail(Recipe recipe) async {
    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (context) => RecipeDetailScreen(
          recipe: recipe,
          userIngredientIds: [],
        ),
      ),
    );

    await _loadFavorites();
  }

  /// Revine la fila de rețete, rămânând autentificat
  void _backToRecipes() {
    if (Navigator.of(context).canPop()) {
      // Flux normal: ecranele principale sunt dedesubt, dă pop până la ele
      Navigator.pop(context, true);
    } else {
      // Deschis direct după autentificare: nu este nimic dedesubt, așa că
      // reconstruiește ecranele principale direct pe fila de rețete
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/ingredients',
        (route) => false,
        arguments: 1,
      );
    }
  }

  /// Șterge o rețetă doar din profilul utilizatorului
  ///
  /// Rețeta în sine rămâne în lista globală de rețete, deci apare în continuare
  /// pe ecranul de rețete, iar ingredientele ei rămân neatinse; se elimină doar
  /// referința utilizatorului, eliberând un loc de contribuție
  Future<void> _deleteRecipe(Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Remove recipe')),
        content: Text(
          tr(
            'Remove "{title}" from your profile? It will still be visible on the recipes screen.',
            {'title': trRecipeTitle(recipe)},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('Cancel')),
          ),

          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('Remove')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _currentUser = _currentUser.copyWith(
        recipeIds: _currentUser.recipeIds.where((id) => id != recipe.id).toList(),
      );
      await UserStorage.loginUser(_currentUser);
      if (mounted) {
        setState(() {}); // Reîmprospătează ecranul
      }
    }
  }

  /// Deautentifică utilizatorul
  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Logout')),
        content: Text(tr('Are you sure you want to logout?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('Cancel')),
          ),

          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('Logout')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Șterge utilizatorul curent și revino la autentificare
      await UserStorage.clearCurrentUser();
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }
}
