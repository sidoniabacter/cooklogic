// Teste pentru insigna de schimbare a rangului din antetul jocului și pentru
// urmărirea seriilor zilnice din spatele calendarului ecranului de realizări.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/screens/achievements_screen.dart';
import 'package:flutter_application_cooklogic/theme/game_theme.dart';
import 'package:flutter_application_cooklogic/utils/game_state.dart';
import 'package:flutter_application_cooklogic/widgets/game_header.dart';

/// Înfășoară [child] într-un MaterialApp cu tema jocului.
Widget _wrap(Widget child) {
  return MaterialApp(theme: GameTheme.themeData, home: Scaffold(body: child));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GameState.reset();
  });

  tearDown(() {
    // Repune paleta pe rangul 1, ca testele să nu se contamineze între ele
    GameTheme.syncLevel(1);
  });

  group('Rank-change badge', () {
    testWidgets('leveling into a new rank announces it in the header', (
      tester,
    ) async {
      // Nivelul 5 necesită 1000+2000+3000+4000 XP de la nivelul 1
      GameState.addPoints(10000);
      GameTheme.syncLevel(GameState.level);

      expect(GameState.announcedRank, 'Basil & Herb');

      await tester.pumpWidget(
        _wrap(GameHeader(selectedIngredientCount: 0)),
      );
      await tester.pumpAndSettle();

      expect(find.text('New kitchen unlocked: Basil & Herb'), findsOneWidget);
    });

    testWidgets('no badge while the rank stays the same', (tester) async {
      GameState.addPoints(100);
      GameTheme.syncLevel(GameState.level);

      expect(GameState.announcedRank, isNull);

      await tester.pumpWidget(
        _wrap(GameHeader(selectedIngredientCount: 0)),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('New kitchen unlocked'), findsNothing);
    });

    testWidgets('the badge follows the active rank only', (tester) async {
      GameState.addPoints(10000);
      GameTheme.syncLevel(GameState.level);
      expect(GameState.announcedRank, 'Basil & Herb');

      // Revenirea pe paleta veche ascunde bannerul
      GameTheme.syncLevel(1);
      await tester.pumpWidget(
        _wrap(GameHeader(selectedIngredientCount: 0)),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('New kitchen unlocked'), findsNothing);
    });
  });

  group('Daily streak tracking', () {
    test('first active day starts a streak of 1', () {
      GameState.recordDailyActivity(today: DateTime(2026, 12, 10));

      expect(GameState.streakCount, 1);
      expect(GameState.bestStreak, 1);
      expect(GameState.activeDays, contains('2026-12-10'));
    });

    test('a consecutive day extends the streak', () {
      GameState.recordDailyActivity(today: DateTime(2026, 12, 10));
      GameState.recordDailyActivity(today: DateTime(2026, 12, 11));

      expect(GameState.streakCount, 2);
      expect(GameState.bestStreak, 2);
    });

    test('the same day is counted only once', () {
      GameState.recordDailyActivity(today: DateTime(2026, 12, 10));
      GameState.recordDailyActivity(today: DateTime(2026, 12, 10));

      expect(GameState.streakCount, 1);
      expect(GameState.activeDays.where((d) => d == '2026-12-10').length, 1);
    });

    test('a missed day resets the streak but keeps the best', () {
      GameState.recordDailyActivity(today: DateTime(2026, 12, 10));
      GameState.recordDailyActivity(today: DateTime(2026, 12, 11));
      GameState.recordDailyActivity(today: DateTime(2026, 12, 14));

      expect(GameState.streakCount, 1);
      expect(GameState.bestStreak, 2);
      expect(GameState.activeDays.length, 3);
    });

    test('streak data survives save and load', () async {
      await GameState.loadProgress('streak_tester');
      GameState.recordDailyActivity(today: DateTime(2026, 12, 10));
      GameState.recordDailyActivity(today: DateTime(2026, 12, 11));
      await GameState.saveProgress();

      await GameState.loadProgress('streak_tester');

      expect(GameState.streakCount, 2);
      expect(GameState.bestStreak, 2);
      expect(GameState.activeDays, contains('2026-12-10'));
    });
  });

  group('Achievements screen streak calendar', () {
    testWidgets('shows the streak header and stamps the active day', (
      tester,
    ) async {
      GameState.recordDailyActivity();

      await tester.pumpWidget(_wrap(const AchievementsScreen()));
      await tester.pumpAndSettle();

      expect(find.textContaining('Streak: 1 day'), findsOneWidget);
      expect(find.text('Best: 1'), findsOneWidget);
      // farfuria ștampilată pe ziua activă din grilă
      expect(find.byIcon(Icons.restaurant), findsWidgets);
    });

    testWidgets('a fresh user sees the zero-streak hint', (tester) async {
      await tester.pumpWidget(_wrap(const AchievementsScreen()));
      await tester.pumpAndSettle();

      expect(
        find.text('Open the app daily to grow your streak'),
        findsOneWidget,
      );
    });
  });
}
