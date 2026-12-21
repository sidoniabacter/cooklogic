import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/game_theme.dart';
import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../widgets/arrow_key_scrolling.dart';
import '../widgets/animations.dart';
import '../widgets/language_selector.dart';

/// Pagina de start pentru CookLogic - o aplicație care creează rețete din ingredientele disponibile
/// Această versiune are o temă de joc!
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<StartPage> createState() => _StartPageState();
}

/// Clasa _StartPageState encapsulează datele sau comportamentul asociate acestei entități.
class _StartPageState extends State<StartPage> with ArrowKeyScrolling<StartPage>,
    LocalizationRefreshMixin<StartPage> {
  // Controller de derulare pentru navigarea conținutului paginii cu săgețile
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
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('CookLogic')),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: const <Widget>[
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: LanguageSelector(),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [GameTheme.bgTop, GameTheme.bgBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Scrollbar(
          thumbVisibility: false,
          trackVisibility: false,
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo-ul jocului
                  StaggeredEntrance(
                    index: 0,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Inel exterior
                        Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [GameTheme.orange500, GameTheme.yellow500],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: GameTheme.orange500.withValues(alpha: 0.5),
                                blurRadius: 20,
                                spreadRadius: 5,
                                offset: const Offset(0, 0),
                              ),
                            ],
                          ),
                        ),
                        // Icona interioară
                        Container(
                          width: 120,
                          height: 120,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: Center(
                            child: Icon(
                              Icons.restaurant_menu,
                              size: 60,
                              color: GameTheme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Titlu cu efect de joc
                  StaggeredEntrance(
                    index: 1,
                    child: Text(
                      tr('CookLogic'),
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        foreground: Paint()
                          ..shader = LinearGradient(
                            colors: [
                              GameTheme.orange500,
                              GameTheme.yellow500,
                              GameTheme.accentColor,
                            ],
                          ).createShader(const Rect.fromLTWH(0, 0, 200, 100)),
                        shadows: [
                          Shadow(
                            color: GameTheme.orange500.withValues(alpha: 0.5),
                            offset: const Offset(0, 4),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Accentul sezonier: chipul se apasă și deschide lista
                  // de rețete sezoniere
                  if (GameTheme.seasonalAccent != null)
                    StaggeredEntrance(
                      index: 2,
                      child: PressableScale(
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/seasonal',
                            arguments: GameTheme.seasonalAccent!.key,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: GameTheme.seasonalAccent!.color.withValues(alpha: 0.5),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: GameTheme.seasonalAccent!.color.withValues(
                                    alpha: 0.2,
                                  ),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  GameTheme.seasonalAccent!.icon,
                                  size: 16,
                                  color: GameTheme.seasonalAccent!.color,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  tr(GameTheme.seasonalAccent!.label),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Subtitlu
                  StaggeredEntrance(
                    index: 2,
                    child: Text(
                      tr('Create recipes with the ingredients you have on hand'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade800,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Descriere
                  StaggeredEntrance(
                    index: 3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: GameTheme.orange500.withValues(alpha: 0.2),
                            blurRadius: 8,
                            spreadRadius: 2,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        tr(
                          'Become a master chef! Collect ingredients, unlock recipes, and earn points as you discover delicious meals using what you already have in your kitchen.',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Lista de funcționalități
                  StaggeredEntrance(
                    index: 4,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FeatureChip(text: tr('⭐ Earn XP'), icon: Icons.star),

                        const SizedBox(width: 16),

                        FeatureChip(
                          text: tr('🏆 Achievements'),
                          icon: Icons.emoji_events,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  StaggeredEntrance(
                    index: 5,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FeatureChip(text: tr('🎮 Game Mode'), icon: Icons.games),

                        const SizedBox(width: 16),

                        FeatureChip(
                          text: tr('👨‍🍳 Level Up'),
                          icon: Icons.emoji_food_beverage,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Butonul „Joacă acum" cu efect de joc
                  StaggeredEntrance(
                    index: 6,
                    child: PressableScale(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: GameTheme.buttonGradient,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: GameTheme.orange500.withValues(alpha: 0.5),
                              blurRadius: 12,
                              spreadRadius: 2,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.play_arrow, size: 28, color: Colors.white),
                          label: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            child: Text(
                              tr('PLAY NOW'),
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          onPressed: () {
                            // Navighează la pagina principală de ingrediente
                            Navigator.pushNamed(context, '/ingredients');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Elemente decorative
                  StaggeredEntrance(
                    index: 7,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.star,
                            size: 20,
                            color: GameTheme.orange300,
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget de chip pentru o funcționalitate
class FeatureChip extends StatelessWidget {
  final String text;
  final IconData icon;

  const FeatureChip({super.key, required this.text, required this.icon});

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    return PressableScale(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: GameTheme.orange500.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: GameTheme.orange500, size: 18),

            const SizedBox(width: 6),

            Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
