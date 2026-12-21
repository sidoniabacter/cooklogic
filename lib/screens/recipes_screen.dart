import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../theme/game_theme.dart';
import '../models/recipe.dart';
import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/content_localization.dart';
import '../utils/recipe_matcher.dart';
import '../utils/game_feedback.dart';
import '../utils/game_state.dart';
import '../widgets/arrow_key_scrolling.dart';
import '../widgets/animations.dart';
import 'recipe_detail_screen.dart';

/// Ecran pentru afișarea rețetelor potrivite cu ingredientele selectate de utilizator
///
/// Ecranul arată rețetele sortate după procentul de potrivire, cu filtre și opțiuni de sortare.
/// Această versiune are un aspect de joc.
class RecipesScreen extends StatefulWidget {
  final List<String> selectedIngredientIds;

  final Function(String)? onIngredientAdded;

  /// Ingredientul din modul „gătește cu acesta”: când e setat, lista arată
  /// doar rețetele care îl conțin. Null = filtrul e dezactivat.
  final String? useItUpIngredientId;

  /// Apelat când utilizatorul șterge filtrul „gătește cu acesta”.
  final VoidCallback? onUseItUpCleared;

  /// Dacă această filă este cea selectată. Ecranele din IndexedStack rămân
  /// active cât timp sunt ascunse și nu trebuie să reacționeze atunci la săgeți.
  final bool isActive;

  const RecipesScreen({
    super.key,
    required this.selectedIngredientIds,
    this.onIngredientAdded,
    this.useItUpIngredientId,
    this.onUseItUpCleared,
    this.isActive = true,
  });

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<RecipesScreen> createState() => _RecipesScreenState();
}

/// Clasa _RecipesScreenState encapsulează datele sau comportamentul asociate acestei entități.
class _RecipesScreenState extends State<RecipesScreen>
    with ArrowKeyScrolling<RecipesScreen>, LocalizationRefreshMixin<RecipesScreen> {
  double _minMatchThreshold = 0.5; // Implicit: afișează rețete cu potrivire de cel puțin 50%
  SortOption _sortOption = SortOption.bestMatch;
  String _searchQuery = '';
  final ScrollController _scrollController = ScrollController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  /// Inițializează starea widget-ului și resursele necesare.
  void initState() {
    super.initState();

    registerArrowKeyScrolling();

    bindInputFocusNode(_searchFocusNode);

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
  void didUpdateWidget(RecipesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    arrowKeysActive = widget.isActive;

    // Dacă ingredientul filtrat a fost deselectat între timp, filtrul
    // „gătește cu acesta” nu mai are sens și se șterge după frame.
    final filteredId = widget.useItUpIngredientId;
    if (filteredId != null && !widget.selectedIngredientIds.contains(filteredId)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onUseItUpCleared?.call();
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
    super.dispose();
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    // Calculează procentul de potrivire pentru fiecare rețetă o dată la fiecare
    // reconstrucție, apoi reutilizează scorurile pentru filtrare, sortare, statistici și carduri
    final matchScores = RecipeMatcher.calculateMatchPercentages(
      allRecipes: SampleData.recipes,
      userIngredientIds: widget.selectedIngredientIds,
    );

    // Obține rețetele potrivite
    final matchingRecipes = RecipeMatcher.findMatchingRecipesFromScores(
      matchScores,
      minMatchThreshold: _minMatchThreshold,
    );

    // Aplică sortarea
    final sortedRecipes = _sortRecipes(matchingRecipes);

    // Aplică filtrul „gătește cu acest ingredient", apoi căutarea
    final useItUpRecipes = _filterByUseItUp(sortedRecipes);
    final filteredRecipes = _filterBySearch(useItUpRecipes);

    // Calculează statisticile din scorurile precalculare
    final stats = RecipeMatcher.getMatchingStatsFromScores(
      allRecipes: SampleData.recipes,
      matchScores: matchScores,
    );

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
                    // Filtrul „gătește cu acest ingredient”
                    _buildUseItUpBanner(),

                    // Banner de statistici cu stil de joc
                    if (widget.selectedIngredientIds.isNotEmpty) ...[
                      Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [GameTheme.orange100, GameTheme.tintLemon],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: GameTheme.orange500.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              tr('🎯 Your Progress'),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: GameTheme.orange500,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _buildStatItem(
                                  Icons.kitchen,
                                  tr('{count} Ingredients', {
                                    'count': widget.selectedIngredientIds.length,
                                  }),
                                  GameTheme.accentColor,
                                ),

                                _buildStatItem(
                                  Icons.restaurant_menu,
                                  tr('{count} Recipes', {'count': stats['totalMatches']}),
                                  Colors.green,
                                ),

                                _buildStatItem(
                                  Icons.star,
                                  tr('{count} Perfect', {'count': stats['exactMatches']}),
                                  GameTheme.deepOrange500,
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),

                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _buildStatItem(
                                  Icons.leaderboard,
                                  tr('Level {level}', {'level': GameState.level}),
                                  Colors.purple,
                                ),

                                _buildStatItem(
                                  Icons.monetization_on,
                                  tr('{points} XP', {'points': GameState.points}),
                                  GameTheme.deepOrange500,
                                ),

                                _buildStatItem(
                                  Icons.emoji_events,
                                  tr('{count} Badges', {
                                    'count': GameState.unlockedAchievements.length,
                                  }),
                                  GameTheme.accentColor,
                                  onTap: () {
                                    GameFeedback.tap();
                                    Navigator.pushNamed(
                                      context,
                                      '/achievements',
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Bară de căutare cu stil de joc
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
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
                            labelText: tr('🔍 Search recipes'),
                            hintText: tr('e.g., Pancakes, Chicken Stir Fry'),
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

                    // Filtre și sortare cu stil de joc
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 520;
                          final matchFilter = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('🎯 Min Match'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: GameTheme.orange500,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Slider(
                                value: _minMatchThreshold,
                                min: 0.0,
                                max: 1.0,
                                divisions: 10,
                                label: '${(_minMatchThreshold * 100).toStringAsFixed(0)}%',
                                activeColor: GameTheme.orange500,
                                inactiveColor: GameTheme.orange100,
                                thumbColor: Colors.orange.shade700,
                                onChanged: (value) {
                                  setState(() {
                                    _minMatchThreshold = value;
                                  });
                                },
                              ),
                            ],
                          );
                          final sortFilter = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('🔽 Sort by'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: GameTheme.orange500,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              DropdownButtonFormField<SortOption>(
                                isExpanded: true,
                                initialValue: _sortOption,
                                items: SortOption.values.map((option) {
                                  return DropdownMenuItem(
                                    value: option,
                                    child: Text(
                                      tr(option.displayName),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _sortOption = value;
                                    });
                                  }
                                },
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                ),
                              ),
                            ],
                          );

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: GameTheme.orange50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: GameTheme.orange200,
                                width: 1,
                              ),
                            ),
                            child: compact
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      matchFilter,
                                      const SizedBox(height: 8),
                                      sortFilter,
                                    ],
                                  )
                                : Row(
                                    children: [
                                      Expanded(child: matchFilter),
                                      Container(
                                        width: 1,
                                        height: 40,
                                        color: GameTheme.orange200,
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                        ),
                                      ),
                                      Expanded(child: sortFilter),
                                    ],
                                  ),
                          );
                        },
                      ),
                    ),

                    // Numărul de rețete
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Text(
                        filteredRecipes.isEmpty
                            ? widget.selectedIngredientIds.isEmpty
                                  ? tr('🎮 Select some ingredients to discover recipes!')
                                  : tr(
                                      '😢 No recipes match your ingredients. Try lowering the match threshold.',
                                    )
                            : filteredRecipes.length == 1
                            ? tr('✨ {count} recipe found!', {
                                'count': filteredRecipes.length,
                              })
                            : tr('✨ {count} recipes found!', {
                                'count': filteredRecipes.length,
                              }),
                        style: TextStyle(
                          color: filteredRecipes.isEmpty
                              ? GameTheme.orange500
                              : Colors.green.shade700,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              if (filteredRecipes.isEmpty)
                SliverToBoxAdapter(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 200),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.restaurant_menu,
                            size: 80,
                            color: GameTheme.orange300,
                          ),

                          const SizedBox(height: 16),

                          Text(
                            widget.selectedIngredientIds.isEmpty
                                ? tr('No ingredients selected')
                                : tr('No matching recipes found'),
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),
                          if (widget.selectedIngredientIds.isNotEmpty)
                            ElevatedButton.icon(
                              icon: const Icon(Icons.arrow_back),
                              label: Text(tr('Back to Ingredients')),
                              onPressed: () {
                                GameFeedback.tap();
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: GameTheme.orange500,
                                foregroundColor: Colors.white,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final recipe = filteredRecipes[index];
                      final matchPercentage = matchScores[recipe]!;
                      final matchPercentageInt = (matchPercentage * 100).toInt();

                      // Cardul alunecă în listă cu o întârziere eșalonată
                      return StaggeredEntrance(
                        index: index,
                        child: _buildRecipeCard(
                          context,
                          recipe,
                          matchPercentage,
                          matchPercentageInt,
                        ),
                      );
                    }, childCount: filteredRecipes.length),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Construiește o statistică pentru banner
  Widget _buildStatItem(IconData icon, String text, Color color, {VoidCallback? onTap}) {
    final item = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),

          const SizedBox(width: 6),

          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return item;

    return GestureDetector(onTap: onTap, child: item);
  }

  /// Construiește un widget de card pentru rețetă, cu stil de joc
  Widget _buildRecipeCard(
    BuildContext context,
    Recipe recipe,
    double matchPercentage,
    int matchPercentageInt,
  ) {
    // Obține ingredientele lipsă
    final missingIngredients = recipe.getMissingIngredients(
      widget.selectedIngredientIds,
      SampleData.ingredients,
    );

    // Stabilește dacă rețeta este nouă pentru utilizator
    final isNew = !GameState.isRecipeCompleted(recipe.id);

    // Verifică starea substituțiilor
    final substitutionStatus = recipe.getSubstitutionStatus(widget.selectedIngredientIds);
    final canBeMadeWithSubs = substitutionStatus['canBeMadeWithSubstitutions'] as bool;
    final isMakeableWithSubs = canBeMadeWithSubs && matchPercentage < 1.0;

    return GestureDetector(
      onTap: () {
        GameFeedback.tap();
        // Marchează rețeta ca finalizată la vizualizare
        if (isNew) {
          GameState.completeRecipe(
            recipeId: recipe.id,
            difficulty: recipe.difficulty,
            ingredientCount: recipe.requiredIngredientIds.length,
            prepTimeMinutes: recipe.prepTimeMinutes,
            category: recipe.category,
            isPerfectMatch: matchPercentage >= 1.0,
          );
        }

        Navigator.push(
          context,

          MaterialPageRoute(
            builder: (context) => RecipeDetailScreen(
              recipe: recipe,
              userIngredientIds: widget.selectedIngredientIds,
              onIngredientAdded: widget.onIngredientAdded,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: isNew
              ? LinearGradient(
                  colors: [Colors.white, const Color(0xFFFFF3E0)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
          border: isNew ? Border.all(color: GameTheme.orange200, width: 2) : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Loc rezervat pentru imaginea rețetei, cu stil de joc
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [GameTheme.orange100, GameTheme.tintLemon],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: GameTheme.orange200,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.restaurant,
                        size: 35,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),
                  // Informații despre rețetă
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Rând de antet cu insignă de „nou" și insignă de substituție
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                trRecipeTitle(recipe),
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: isNew ? GameTheme.orange800 : Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isNew)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: GameTheme.orange500,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  tr('NEW'),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                            const SizedBox(width: 4),
                            if (isMakeableWithSubs)
                              Tooltip(
                                message: tr('All missing ingredients have substitutes'),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.auto_fix_high,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 4),

                        Text(
                          trRecipeDescription(recipe),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 8),
                        // Rând de statistici
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            // Insignă de potrivire: "sare" când
                            // procentul se schimbă la retragerea unei
                            // selecții de ingrediente
                            PopOnChange(
                              trigger: matchPercentageInt,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getMatchColor(matchPercentage),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$matchPercentageInt%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),

                            // Stele de dificultate
                            Row(
                              children: List.generate(5, (index) {
                                return Icon(
                                  index < recipe.difficulty.toInt()
                                      ? Icons.star
                                      : Icons.star_border,
                                  size: 14,
                                  color: Colors.amber.shade700,
                                );
                              }),
                            ),

                            // Timp de preparare
                            Row(
                              children: [
                                Icon(
                                  Icons.timer,
                                  size: 14,
                                  color: Colors.grey.shade600,
                                ),

                                const SizedBox(width: 4),

                                Text(
                                  tr('{minutes}min', {
                                    'minutes': recipe.prepTimeMinutes,
                                  }),
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),
                        // Ingrediente lipsă (dacă există)
                        if (missingIngredients.isNotEmpty && matchPercentage < 1.0)
                          Text(
                            tr('➕ Need: {ingredients}', {
                              'ingredients': missingIngredients
                                  .map((i) => trIngredientName(i))
                                  .join(', '),
                            }),
                            style: TextStyle(
                              color: Colors.orange.shade700,
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                            ),
                          ),

                        const SizedBox(height: 4),
                        // Etichetă de categorie
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: GameTheme.orange50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: GameTheme.orange200),
                          ),
                          child: Text(
                            tr(recipe.category),
                            style: TextStyle(
                              color: Colors.orange.shade700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Obține culoarea pentru insigna de potrivire
  Color _getMatchColor(double matchPercentage) {
    if (matchPercentage >= 0.9) return Colors.green;
    if (matchPercentage >= 0.7) return Colors.lightGreen;
    if (matchPercentage >= 0.5) return Colors.orange;
    if (matchPercentage >= 0.3) return Colors.amber;
    return Colors.red;
  }

  /// Filtrează rețetele la cele care folosesc ingredientul din „gătește cu acesta"
  List<Recipe> _filterByUseItUp(List<Recipe> recipes) {
    final ingredientId = widget.useItUpIngredientId;
    if (ingredientId == null) return recipes;

    return recipes.where((recipe) => recipe.requiredIngredientIds.contains(ingredientId)).toList();
  }

  /// Construiește bannerul „Gătești cu:" care se poate închide, pentru filtrul „gătește cu acesta"
  Widget _buildUseItUpBanner() {
    final ingredientId = widget.useItUpIngredientId;
    if (ingredientId == null) return const SizedBox.shrink();

    final ingredient = SampleData.findIngredientById(ingredientId);
    final name = ingredient != null ? trIngredientName(ingredient) : tr('Unknown');

    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: GameTheme.orange100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: GameTheme.orange300, width: 2),
        ),
        child: Row(
          children: [
            Icon(Icons.outdoor_grill, size: 18, color: GameTheme.orange700),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tr('🍳 Cooking with: {name}', {'name': name}),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: GameTheme.orange800,
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.close, size: 18, color: GameTheme.orange700),
              tooltip: tr('Clear filter'),
              onPressed: () {
                GameFeedback.tap();
                widget.onUseItUpCleared?.call();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Sortează rețetele în funcție de opțiunea selectată
  List<Recipe> _sortRecipes(List<Recipe> recipes) {
    switch (_sortOption) {
      case SortOption.bestMatch:
        return List.from(recipes); // Deja sortate după procentul de potrivire
      case SortOption.name:
        return [...recipes]..sort((a, b) => trRecipeTitle(a).compareTo(trRecipeTitle(b)));
      case SortOption.prepTime:
        return [...recipes]..sort((a, b) => a.prepTimeMinutes.compareTo(b.prepTimeMinutes));
      case SortOption.difficulty:
        return [...recipes]..sort((a, b) => a.difficulty.compareTo(b.difficulty));
      case SortOption.servings:
        return [...recipes]..sort((a, b) => a.servings.compareTo(b.servings));
    }
  }

  /// Filtrează rețetele după interogarea de căutare
  List<Recipe> _filterBySearch(List<Recipe> recipes) {
    if (_searchQuery.isEmpty) return recipes;

    final query = _searchQuery.toLowerCase();
    return recipes.where((recipe) {
      return recipe.title.toLowerCase().contains(query) ||
          trRecipeTitle(recipe).toLowerCase().contains(query) ||
          recipe.description.toLowerCase().contains(query) ||
          trRecipeDescription(recipe).toLowerCase().contains(query) ||
          recipe.category.toLowerCase().contains(query) ||
          tr(recipe.category).toLowerCase().contains(query);
    }).toList();
  }
}

/// Opțiuni de sortare pentru rețete
enum SortOption {
  bestMatch('Best Match'),

  name('Name'),

  prepTime('Prep Time'),

  difficulty('Difficulty'),

  servings('Servings');

  final String displayName;

  const SortOption(this.displayName);
}
