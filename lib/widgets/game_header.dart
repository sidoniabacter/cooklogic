import 'package:material_ui/material_ui.dart';

import '../theme/game_theme.dart';
import '../utils/game_state.dart';

/// Game header widget that displays points, level, and achievements
///
/// This creates a game-like header with XP bar, level, and points
class GameHeader extends StatelessWidget {
  final int selectedIngredientCount;

  const GameHeader({super.key, required this.selectedIngredientCount});

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    // Update game state with ingredient count
    GameState.checkIngredientCount(selectedIngredientCount);

    return Container(
      decoration: const BoxDecoration(
        gradient: GameTheme.headerGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange,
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
          // Level and points row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Level badge
              _buildLevelBadge(),

              // Coins/points
              _buildPointsDisplay(),
            ],
          ),

          const SizedBox(height: 16),

          // XP progress bar
          _buildXPBar(),

          const SizedBox(height: 12),

          // Ingredient count
          _buildIngredientCount(),

          // New achievements banner
          if (GameState.unlockedAchievements.isNotEmpty) ...[
            const SizedBox(height: 8),

            _buildAchievementBanner(),
          ],
        ],
      ),
    );
  }

  /// Builds the level badge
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, color: GameTheme.starColor, size: 24),

          const SizedBox(width: 8),

          Text(
            'Level ${GameState.level}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the points display
  Widget _buildPointsDisplay() {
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.monetization_on, color: GameTheme.coinColor, size: 24),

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

          const Text(
            'XP',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the XP progress bar
  Widget _buildXPBar() {
    final progress = GameState.xpProgress;
    final nextLevelXP = GameState.xpForNextLevel;
    final currentXP = GameState.points % nextLevelXP;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Level ${GameState.level} → ${GameState.level + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Stack(
          children: [
            // Background bar
            Container(
              height: 12,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            // Progress bar
            Container(
              height: 12,
              width: 200 * progress,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.orange, Colors.yellow],
                ),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ],
        ),

        const SizedBox(height: 4),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$currentXP XP',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
              ),
            ),

            Text(
              '$nextLevelXP XP',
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

  /// Builds the ingredient count display
  Widget _buildIngredientCount() {
    return Container(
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
          const Icon(Icons.kitchen, color: Colors.orange, size: 20),

          const SizedBox(width: 8),

          Text(
            '$selectedIngredientCount Ingredients Selected',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the achievement banner
  Widget _buildAchievementBanner() {
    final latestAchievement = GameState.unlockedAchievements.last;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: latestAchievement.color.withValues(alpha: 0.2),
        border: Border.all(color: latestAchievement.color, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(latestAchievement.icon, color: latestAchievement.color, size: 20),

          const SizedBox(width: 8),

          Text(
            'New: ${latestAchievement.name}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: latestAchievement.color,
            ),
          ),

          const SizedBox(width: 8),

          Text(
            '+${latestAchievement.points} XP',
            style: TextStyle(
              fontSize: 12,
              color: GameTheme.coinColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
