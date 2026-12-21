import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/game_state.dart';
import '../widgets/arrow_key_scrolling.dart';
import '../widgets/animations.dart';
import '../widgets/streak_calendar.dart';

/// Ecran care afișează toate realizările, cu starea deblocat/blocat.
///
/// Se deschide din statistica "N Badges" de pe ecranul Rețete
class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

/// Clasa _AchievementsScreenState encapsulează datele sau comportamentul asociate acestei entități.
class _AchievementsScreenState extends State<AchievementsScreen>
    with ArrowKeyScrolling<AchievementsScreen>,
    LocalizationRefreshMixin<AchievementsScreen> {
  // Controler de scroll, pentru ca tastele săgeată să poată derula lista de realizări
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
    final unlockedIds = GameState.unlockedAchievements.map((a) => a.id).toSet();
    final allAchievements = GameState.achievements.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr('Achievements ({unlocked}/{total})', {
            'unlocked': unlockedIds.length,
            'total': allAchievements.length,
          }),
        ),
      ),
      body: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        // Elementul 0 este calendarul de streak, urmat de realizări
        itemCount: allAchievements.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: StaggeredEntrance(index: 0, child: StreakCalendar()),
            );
          }

          final achievement = allAchievements[index - 1];
          final isUnlocked = unlockedIds.contains(achievement.id);

          // Cardul alunecă în listă cu o întârziere eșalonată
          return StaggeredEntrance(
            index: index,
            child: _buildAchievementCard(achievement, isUnlocked),
          );
        },
      ),
    );
  }

  /// Construiește un card de realizare, estompat atunci când este blocată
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
          tr(achievement.name),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isUnlocked ? null : Colors.grey,
          ),
        ),
        subtitle: Text(tr(achievement.description)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '+${tr('{points} XP', {'points': achievement.points})}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),

            Text(
              tr(isUnlocked ? 'Unlocked' : 'Locked'),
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
