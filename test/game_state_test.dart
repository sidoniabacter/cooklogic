import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/screens/achievements_screen.dart';
import 'package:flutter_application_cooklogic/utils/game_state.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    GameState.reset();
  });

  group('GameState per-user persistence', () {
    test('loadProgress with no saved data starts fresh', () async {
      await GameState.loadProgress('user-a');

      expect(GameState.points, 0);
      expect(GameState.level, 1);
      expect(GameState.unlockedAchievements, isEmpty);
      expect(GameState.completedRecipesCount, 0);
    });

    test('completeRecipe awards points and persists them', () async {
      await GameState.loadProgress('user-a');
      final pointsBefore = GameState.points;

      GameState.completeRecipe(
        recipeId: 'r1',
        difficulty: 1.0,
        ingredientCount: 4,
        prepTimeMinutes: 30,
        category: 'breakfast',
        isPerfectMatch: true,
      );

      expect(GameState.points, greaterThan(pointsBefore));
      expect(GameState.isRecipeCompleted('r1'), isTrue);
      expect(
        GameState.unlockedAchievements.any((a) => a.id == 'first_recipe'),
        isTrue,
      );

      // Lasă timp salvării fire-and-forget să se finalizeze
      await GameState.saveProgress();

      // O reîncărcare restaurează starea salvată
      await GameState.loadProgress('user-a');
      // 50 bază + 20 dificultate (1.0) + 20 ingrediente (4x5) + first_recipe
      // (50) + perfect_match (100); timpul de pregătire 30 nu e rapid, deci fără bonus
      expect(GameState.points, pointsBefore + 240);
      expect(GameState.isRecipeCompleted('r1'), isTrue);
    });

    test('progress is separate per user', () async {
      await GameState.loadProgress('user-a');
      GameState.addPoints(300);
      await GameState.saveProgress();

      await GameState.loadProgress('user-b');
      expect(GameState.points, 0);
      expect(GameState.level, 1);

      // Progresul utilizatorului A este neatins
      await GameState.loadProgress('user-a');
      expect(GameState.points, 300);
    });

    test('addPoints levels up when passing the XP threshold', () async {
      await GameState.loadProgress('user-a');

      GameState.addPoints(GameState.xpForNextLevel + 100);

      expect(GameState.level, 2);
      expect(GameState.points, 100);

      await GameState.saveProgress();
      await GameState.loadProgress('user-a');
      expect(GameState.level, 2);
      expect(GameState.points, 100);
    });

    test('completeRecipe does not award points twice for one recipe',
        () async {
      await GameState.loadProgress('user-a');

      GameState.completeRecipe(
        recipeId: 'r1',
        difficulty: 2.0,
        ingredientCount: 3,
        prepTimeMinutes: 20,
        category: 'lunch',
        isPerfectMatch: false,
      );
      final pointsAfterFirst = GameState.points;

      GameState.completeRecipe(
        recipeId: 'r1',
        difficulty: 2.0,
        ingredientCount: 3,
        prepTimeMinutes: 20,
        category: 'lunch',
        isPerfectMatch: false,
      );

      expect(GameState.points, pointsAfterFirst);
    });
  });

  group('AchievementsScreen', () {
    testWidgets('renders all achievements with locked state by default',
        (WidgetTester tester) async {
      // Suprafață înaltă: calendarul de streak ocupă începutul listei, iar
      // lista leneșă trebuie să construiască toate cele 7 carduri
      await tester.binding.setSurfaceSize(const Size(800, 4000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await GameState.loadProgress('user-a');

      await tester.pumpWidget(
        const MaterialApp(home: AchievementsScreen()),
      );

      // Toate cele 7 nume de realizări sunt vizibile
      for (final achievement in GameState.achievements.values) {
        expect(find.text(achievement.name), findsOneWidget);
      }

      // Contorul arată 0 deblocate din 7
      expect(find.text('Achievements (0/7)'), findsOneWidget);

      // Eticheta Locked pe fiecare card
      expect(find.text('Locked'), findsNWidgets(7));
      expect(find.text('Unlocked'), findsNothing);
    });

    testWidgets('unlocked achievements show as Unlocked and update the counter',
        (WidgetTester tester) async {
      // Suprafață înaltă, motivul de la testul precedent
      await tester.binding.setSurfaceSize(const Size(800, 4000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await GameState.loadProgress('user-a');
      GameState.completeRecipe(
        recipeId: 'r1',
        difficulty: 1.0,
        ingredientCount: 4,
        prepTimeMinutes: 30,
        category: 'breakfast',
        isPerfectMatch: true,
      );

      await tester.pumpWidget(
        const MaterialApp(home: AchievementsScreen()),
      );

      expect(find.text('Achievements (2/7)'), findsOneWidget);
      expect(find.text('Unlocked'), findsNWidgets(2));
      expect(find.text('Locked'), findsNWidgets(5));
    });
  });
}
