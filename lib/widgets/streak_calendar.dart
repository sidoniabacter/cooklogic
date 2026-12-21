import 'package:material_ui/material_ui.dart';

import '../theme/game_theme.dart';
import '../utils/app_localization.dart';
import '../utils/game_state.dart';

/// Calendarul de streak: o grilă a lunii curente în care zilele de
/// activitate primesc o stemplă, plus contorul curent și cel record.
///
/// Datele vin din GameState.recordDailyActivity, apelat o dată pe zi la
/// încărcarea progresului utilizatorului conectat.
class StreakCalendar extends StatelessWidget {
  /// Luna afișată; null = luna curentă (parametru pentru teste)
  final DateTime? month;

  const StreakCalendar({super.key, this.month});

  /// Cheia de zi 'yyyy-MM-dd', identică cu cea din GameState
  static String _dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    final resolvedMonth = month ?? DateTime.now();
    final activeDayKeys = GameState.activeDays.toSet();
    final todayKey = _dateKey(DateTime.now());
    final weekdayLabels = AppLocalization.locale == romanianLocale
        ? const <String>['L', 'M', 'M', 'J', 'V', 'S', 'D']
        : const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    final firstDay = DateTime(resolvedMonth.year, resolvedMonth.month, 1);
    final daysInMonth = DateTime(
      resolvedMonth.year,
      resolvedMonth.month + 1,
      0,
    ).day;
    // Luni ca prima zi a săptămânii: offset-ul de celule goale dinaintea zilei 1
    final leadingBlanks = firstDay.weekday - DateTime.monday;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: GameTheme.orange200, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                GameState.streakCount == 1
                    ? tr('🔥 Streak: {count} day', {
                        'count': GameState.streakCount,
                      })
                    : tr('🔥 Streak: {count} days', {
                        'count': GameState.streakCount,
                      }),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: GameTheme.orange800,
                ),
              ),
              Text(
                tr('Best: {count}', {'count': GameState.bestStreak}),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          if (GameState.streakCount == 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                tr('Open the app daily to grow your streak'),
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekdayLabels
                .map(
                  (label) => SizedBox(
                    width: 32,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),

          const SizedBox(height: 4),

          ...List.generate((leadingBlanks + daysInMonth + 6) ~/ 7, (weekIndex) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (weekdayIndex) {
                final dayNumber = weekIndex * 7 + weekdayIndex - leadingBlanks + 1;
                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const SizedBox(width: 32, height: 32);
                }

                final date = DateTime(
                  resolvedMonth.year,
                  resolvedMonth.month,
                  dayNumber,
                );
                final isActive = activeDayKeys.contains(_dateKey(date));
                final isToday = _dateKey(date) == todayKey;

                return Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isActive ? GameTheme.orange500 : Colors.transparent,
                    border: isToday && !isActive
                        ? Border.all(color: GameTheme.orange300, width: 2)
                        : null,
                  ),
                  child: isActive
                      ? const Icon(
                          Icons.restaurant,
                          size: 14,
                          color: Colors.white,
                        )
                      : Text(
                          '$dayNumber',
                          style: TextStyle(
                            fontSize: 11,
                            color: isToday ? GameTheme.orange700 : Colors.grey.shade500,
                          ),
                        ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}
