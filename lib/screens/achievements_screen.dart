import 'package:material_ui/material_ui.dart';

import '../utils/game_state.dart';

/// Screen showing all achievements with their unlocked/locked state
///
/// Opened from the "N Badges" stat on the Recipes screen
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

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
          child: isUnlocked
              ? Icon(achievement.icon, color: color)
              : Icon(Icons.lock, color: color),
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
