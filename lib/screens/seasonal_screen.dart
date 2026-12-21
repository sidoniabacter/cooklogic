import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/sample_data.dart';
import '../models/recipe.dart';
import '../screens/recipe_detail_screen.dart';
import '../theme/game_theme.dart';
import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/content_localization.dart';
import '../utils/game_feedback.dart';
import '../widgets/arrow_key_scrolling.dart';
import '../widgets/animations.dart';

/// Ecranul de recomandări sezoniere: rețetele potrivite anotimpului curent,
/// deschis din chipul sezonier de pe pagina de start.
///
/// Nu folosește selecția de ingrediente (pagina de start e înainte de
/// colectare), deci afișează timp, porții și dificultate în loc de procent
/// de potrivire.
class SeasonalScreen extends StatefulWidget {
  /// Cheia sezonului ('spring', 'summer', 'autumn', 'winter')
  final String seasonKey;

  const SeasonalScreen({super.key, required this.seasonKey});

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<SeasonalScreen> createState() => _SeasonalScreenState();
}

/// Clasa _SeasonalScreenState construiește lista de rețete sezoniere.
class _SeasonalScreenState extends State<SeasonalScreen> with ArrowKeyScrolling<SeasonalScreen>,
    LocalizationRefreshMixin<SeasonalScreen> {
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
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    unregisterArrowKeyScrolling();

    _scrollController.dispose();

    super.dispose();
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    final accent = GameTheme.seasonalAccentFor(
      _monthFromSeasonKey(widget.seasonKey),
    );
    final recipes = SampleData.recipesForSeason(widget.seasonKey);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('{season} recipes', {
            'season': accent != null ? tr(accent.label) : tr('Seasonal'),
          }),
        ),
      ),
      body: recipes.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  tr('No seasonal recipes yet'),
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                ),
              ),
            )
          : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                return StaggeredEntrance(
                  index: index,
                  child: _buildRecipeCard(recipes[index], accent),
                );
              },
            ),
    );
  }

  /// Luna de referință pentru cheia de sezon (orice lună din anotimp)
  int _monthFromSeasonKey(String seasonKey) {
    switch (seasonKey) {
      case 'spring':
        return 4;
      case 'summer':
        return 7;
      case 'autumn':
        return 10;
      case 'winter':
        return 1;
      default:
        return DateTime.now().month;
    }
  }

  /// Cardul unei rețete sezoniere, cu acțiune spre detaliu
  Widget _buildRecipeCard(Recipe recipe, SeasonalAccent? accent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: accent?.color.withValues(alpha: 0.4) ?? GameTheme.orange200,
            width: 1.5,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (accent?.color ?? GameTheme.orange500).withValues(
                alpha: 0.15,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.restaurant,
              color: accent?.color ?? GameTheme.orange500,
              size: 24,
            ),
          ),
          title: Text(
            trRecipeTitle(recipe),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              tr('{category} · {minutes} min · serves {servings}', {
                'category': tr(recipe.category),
                'minutes': recipe.prepTimeMinutes,
                'servings': recipe.servings,
              }),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            GameFeedback.tap();
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RecipeDetailScreen(
                  recipe: recipe,
                  userIngredientIds: const [],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
