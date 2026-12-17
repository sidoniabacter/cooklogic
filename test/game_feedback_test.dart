// Unit and widget tests for the sound/haptic feedback utility.
//
// The real audio playback cannot run in tests, so GameFeedback exposes an
// eventSink hook: when it is set, the feedback methods only report the event
// name and skip the sound and vibration. These tests drive the real trigger
// sites (level-up, achievement unlock, perfect match) and assert on the
// reported events.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/screens/recipe_detail_screen.dart';
import 'package:flutter_application_cooklogic/theme/game_theme.dart';
import 'package:flutter_application_cooklogic/utils/game_feedback.dart';
import 'package:flutter_application_cooklogic/utils/game_state.dart';

Widget _wrap(Widget child) {
  return MaterialApp(theme: GameTheme.themeData, home: child);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GameState.reset();
  });

  tearDown(() {
    GameFeedback.eventSink = null;
    GameTheme.syncLevel(1);
  });

  group('GameFeedback event sink', () {
    test('reports levelUp without touching the platform', () {
      final events = <String>[];
      GameFeedback.eventSink = events.add;

      GameFeedback.levelUp();

      expect(events, ['levelUp']);
    });

    test('reports achievementUnlocked and perfectMatch', () {
      final events = <String>[];
      GameFeedback.eventSink = events.add;

      GameFeedback.achievementUnlocked();
      GameFeedback.perfectMatch();

      expect(events, ['achievementUnlocked', 'perfectMatch']);
    });
  });

  group('Level-up feedback', () {
    test('crossing a level fires the levelUp event', () {
      final events = <String>[];
      GameFeedback.eventSink = events.add;

      GameState.addPoints(1000);

      expect(GameState.level, 2);
      expect(events, contains('levelUp'));
    });

    test('points below the threshold fire no event', () {
      final events = <String>[];
      GameFeedback.eventSink = events.add;

      GameState.addPoints(100);

      expect(GameState.level, 1);
      expect(events, isEmpty);
    });
  });

  group('Achievement feedback', () {
    test('unlocking an achievement fires the achievementUnlocked event', () {
      final events = <String>[];
      GameFeedback.eventSink = events.add;

      GameState.checkIngredientCount(10);

      expect(events, contains('achievementUnlocked'));
    });

    test('re-checking does not fire the event again', () {
      final events = <String>[];
      GameFeedback.eventSink = events.add;

      GameState.checkIngredientCount(10);
      events.clear();
      GameState.checkIngredientCount(12);

      expect(events, isEmpty);
    });
  });

  group('Perfect-match feedback', () {
    testWidgets(
      'opening a recipe with all ingredients fires the perfectMatch event',
      (tester) async {
        final events = <String>[];
        GameFeedback.eventSink = events.add;

        final recipe = SampleData.recipes.first;

        await tester.pumpWidget(
          _wrap(
            RecipeDetailScreen(
              recipe: recipe,
              userIngredientIds: recipe.requiredIngredientIds,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(events, contains('perfectMatch'));
      },
    );

    testWidgets(
      'opening a recipe with missing ingredients fires no perfectMatch',
      (tester) async {
        final events = <String>[];
        GameFeedback.eventSink = events.add;

        await tester.pumpWidget(
          _wrap(
            RecipeDetailScreen(
              recipe: SampleData.recipes.first,
              userIngredientIds: const [],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(events, isNot(contains('perfectMatch')));
      },
    );
  });
}
