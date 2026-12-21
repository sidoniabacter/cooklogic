import 'package:material_ui/material_ui.dart';

import '../theme/game_theme.dart';
import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/game_feedback.dart';
import '../utils/game_state.dart';
import 'animations.dart';

/// Widget de antet de joc care afișează punctele, nivelul și realizările
///
/// Creează un antet tip joc, cu bară de XP, nivel și puncte.
/// Barra de XP se animă spre valoarea nouă, iar badge-urile de puncte și
/// ingrediente „sar" când valorile lor se schimbă.
class GameHeader extends StatefulWidget {
  final int selectedIngredientCount;

  const GameHeader({super.key, required this.selectedIngredientCount});

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<GameHeader> createState() => _GameHeaderState();
}

/// Clasa _GameHeaderState encapsulează datele sau comportamentul asociat
/// acestei entități.
class _GameHeaderState extends State<GameHeader> with LocalizationRefreshMixin<GameHeader> {
  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    // Actualizează starea de joc cu numărul de ingrediente selectate
    GameState.checkIngredientCount(widget.selectedIngredientCount);

    // Se reconstruiește și la schimbări de cosmetice, ca pălăria echipată
    // să apară imediat după ce utilizatorul revine din magazin
    return ValueListenableBuilder<int>(
      valueListenable: GameState.cosmeticsNotifier,
      builder: (context, _, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: GameTheme.headerGradient,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
            boxShadow: [
              BoxShadow(
                color: GameTheme.orange500,
                blurRadius: 8,
                spreadRadius: 2,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.only(
            top: 40,
            bottom: 16,
            left: 16,
            right: 16,
          ),
          child: Column(
            children: [
              // Rândul cu nivelul și punctele
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                runAlignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  // Badge-ul de nivel
                  _buildLevelBadge(),

                  // Monedele reale: badge care deschide magazinul
                  _buildCoinBadge(),

                  // Comutatorul de sunet (chime + clickuri)
                  _buildSoundToggle(),

                  // Monedele și punctele
                  _buildPointsDisplay(),
                ],
              ),

              const SizedBox(height: 16),

              // Barra de progres XP
              _buildXPBar(),

              const SizedBox(height: 12),

              // Ingredient count
              _buildIngredientCount(widget.selectedIngredientCount),

              // Banner „bucătărie nouă deblocată” la schimbarea rangului
              if (GameState.announcedRank != null &&
                  GameState.announcedRank == GameTheme.active.name) ...[
                const SizedBox(height: 8),

                _buildRankBadgeBanner(),
              ],

              // Bannerul de realizări noi
              if (GameState.unlockedAchievements.isNotEmpty) ...[
                const SizedBox(height: 8),

                _buildAchievementBanner(),
              ],
            ],
          ),
        );
      },
    );
  }

  /// Construiește badge-ul de nivel
  Widget _buildLevelBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 2,
            children: [
              // Pălăria echipată din magazin, lângă nume/nivel
              if (GameState.equippedHatId != null) ...[
                Text(
                  GameState.findShopItem(GameState.equippedHatId!)?.emoji ?? '',
                  style: const TextStyle(fontSize: 18),
                ),
              ],

              const Icon(Icons.star, color: GameTheme.starColor, size: 24),

              Text(
                tr('Level {level}', {'level': GameState.level}),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),

              // Numele rangului de bucătărie curent, colorat după paleta
              // activă
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: GameTheme.active.tint100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tr(GameTheme.active.name),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: GameTheme.active.deep700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 2),

          // Titlul de bucătar, derivat din nivel
          Text(
            tr(GameState.chefTitle),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  /// Construiește afișarea punctelor
  Widget _buildPointsDisplay() {
    // Badge-ul "sare" de fiecare dată când câștigă XP
    return PopOnChange(
      trigger: GameState.points,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.stars, color: GameTheme.orange500, size: 24),

            const SizedBox(width: 8),

            Text(
              '${GameState.points}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(width: 4),

            Text(
              tr('XP'),
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Comutatorul de sunet: iconă difuzor on/off sincronizată cu setarea
  /// persistată din GameState. La pornirea sunetului se aude un click de
  /// confirmare; la mut rămâne liniște (confirmarea e chiar tăcerea).
  Widget _buildSoundToggle() {
    return ValueListenableBuilder<bool>(
      valueListenable: GameState.soundNotifier,
      builder: (context, enabled, _) {
        return Tooltip(
          message: tr(
            enabled ? 'Sound on — tap to mute' : 'Sound off — tap to unmute',
          ),
          child: GestureDetector(
            onTap: () {
              final newEnabled = !GameState.soundEnabled;
              GameState.setSoundEnabled(newEnabled);
              if (newEnabled) GameFeedback.tap();
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                enabled ? Icons.volume_up : Icons.volume_off,
                size: 22,
                color: enabled ? GameTheme.orange500 : Colors.grey,
              ),
            ),
          ),
        );
      },
    );
  }

  /// Construiește badge-ul de monede; un tap pe el deschide magazinul de
  /// cosmetice.
  /// Ascultă coinsNotifier ca soldul să fie corect și după cumpărături.
  Widget _buildCoinBadge() {
    return ValueListenableBuilder<int>(
      valueListenable: GameState.coinsNotifier,
      builder: (context, coins, _) {
        // Badge-ul "sare" de fiecare dată când se câștigă/ cheltuiesc monede
        return PopOnChange(
          trigger: coins,
          child: Tooltip(
            message: tr('Your coins — tap to open the shop'),
            child: GestureDetector(
              onTap: () {
                GameFeedback.tap();
                Navigator.pushNamed(context, '/shop');
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.monetization_on,
                      color: GameTheme.coinColor,
                      size: 20,
                    ),

                    const SizedBox(width: 6),

                    Text(
                      '$coins',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Construiește bara de progres XP
  Widget _buildXPBar() {
    final progress = GameState.xpProgress;
    final nextLevelXP = GameState.xpForNextLevel;
    final currentXP = GameState.points % nextLevelXP;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Level {current} → {next}', {
            'current': GameState.level,
            'next': GameState.level + 1,
          }),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Stack(
          children: [
            // Barra de fundal
            Container(
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            // Progress bar: lățimea se animază spre noul progres
            // (anterior era o lățime fixă de 200 * progres px, acum e
            // o fracție din bara întreagă)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 12,
                width: double.infinity,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  builder: (context, animatedProgress, _) {
                    return FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: animatedProgress.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [GameTheme.orange500, GameTheme.yellow500],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 4),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('{points} XP', {'points': currentXP}),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
            ),

            Text(
              tr('{points} XP', {'points': nextLevelXP}),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Construiește afișarea numărului de ingrediente
  Widget _buildIngredientCount(int selectedIngredientCount) {
    // Badge-ul "sare" de fiecare dată când se selectează/ deselectează
    // un ingredient
    return PopOnChange(
      trigger: selectedIngredientCount,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.kitchen, color: GameTheme.orange500, size: 20),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                tr('{count} Ingredients Selected', {
                  'count': selectedIngredientCount,
                }),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construiește bannerul „bucătărie nouă deblocată", afișat când rangul
  /// se schimbă
  Widget _buildRankBadgeBanner() {
    final rankName = GameTheme.active.name;

    // Bannerul intră animat când rangul se schimbă în sesiunea curentă
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey(rankName),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          border: Border.all(color: GameTheme.active.deep700, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Icon(Icons.celebration, color: GameTheme.active.deep700, size: 20),
            Text(
              tr('New kitchen unlocked: {rank}', {'rank': tr(rankName)}),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: GameTheme.active.deep800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construiește bannerul de realizări
  Widget _buildAchievementBanner() {
    final latestAchievement = GameState.unlockedAchievements.last;

    // Banner-ul intră animat și se schimbă cu tranziție la fiecare
    // achievement nou
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.3),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: Container(
        key: ValueKey(latestAchievement.id),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: latestAchievement.color.withValues(alpha: 0.2),
          border: Border.all(color: latestAchievement.color, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Icon(latestAchievement.icon, color: latestAchievement.color, size: 20),
            Text(
              tr('New: {name}', {'name': tr(latestAchievement.name)}),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: latestAchievement.color,
              ),
            ),

            Text(
              '+${tr('{points} XP', {'points': latestAchievement.points})}',
              style: TextStyle(
                fontSize: 12,
                color: GameTheme.coinColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
