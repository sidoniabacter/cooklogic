import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/game_state.dart';
import '../widgets/arrow_key_scrolling.dart';

/// Screen showing all achievements with their unlocked/locked state
///
/// Opened from the "N Badges" stat on the Recipes screen
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen>
    with ArrowKeyScrolling<AchievementsScreen> {
  // Scroll controller so the arrow keys can move the achievement list
  final ScrollController _scrollController = ScrollController();

  @override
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
  void dispose() {
    unregisterArrowKeyScrolling();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unlockedIds = GameState.unlockedAchievements.map((a) => a.id).toSet();
    final allAchievements = GameState.achievements.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Achievements (${unlockedIds.length}/${allAchievements.length})',
        ),
      ),
      body: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: allAchievements.length,
        itemBuilder: (context, index) {
          final achievement = allAchievements[index];
          final isUnlocked = unlockedIds.contains(achievement.id);
          return _buildAchievementCard(achievement, isUnlocked);
        },
      ),
    );
  }

  /// Builds one achievement card, greyed out when locked
  Widget _buildAchievementCard(Achievement achievement, bool isUnlocked) {
    final color = isUnlocked ? achievement.color : Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: isUnlocked ? Icon(achievement.icon, color: color) : Icon(Icons.lock, color: color),
        ),
        title: Text(
          achievement.name,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isUnlocked ? null : Colors.grey,
          ),
        ),
        subtitle: Text(achievement.description),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '+${achievement.points} XP',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              isUnlocked ? 'Unlocked' : 'Locked',
              style: TextStyle(
                fontSize: 11,
                color: isUnlocked ? Colors.green : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
