// Teste unitare și widget pentru utilitarul de feedback sonor și haptic.
//
// Redarea audio reală nu poate rula în teste, așa că GameFeedback expune un
// cârlig eventSink: atunci când este setat, metodele de feedback raportează
// doar numele evenimentului și sar peste sunet și vibrație. Testele acestea
// acționează asupra locurilor reale de declanșare (urcare de nivel, deblocare
// de realizare, potrivire perfectă) și verifică evenimentele raportate.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/screens/recipe_detail_screen.dart';
import 'package:flutter_application_cooklogic/screens/shop_screen.dart';
import 'package:flutter_application_cooklogic/theme/game_theme.dart';
import 'package:flutter_application_cooklogic/utils/game_feedback.dart';
import 'package:flutter_application_cooklogic/utils/game_state.dart';
import 'package:flutter_application_cooklogic/widgets/game_header.dart';

/// Înfășoară [child] într-un MaterialApp cu tema jocului.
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

    test('reports tap events', () {
      final events = <String>[];
      GameFeedback.eventSink = events.add;

      GameFeedback.tap();

      expect(events, ['tap']);
    });

    test('sink still reports events while the sound is muted', () {
      final events = <String>[];
      GameFeedback.eventSink = events.add;

      GameState.setSoundEnabled(false);
      GameFeedback.tap();

      expect(events, ['tap']);
      expect(GameFeedback.soundEnabled, isFalse);
    });
  });

  group('Sound setting', () {
    test('is on by default', () {
      expect(GameState.soundEnabled, isTrue);
      expect(GameFeedback.soundEnabled, isTrue);
    });

    test('setSoundEnabled flips the flag and the notifier', () {
      GameState.setSoundEnabled(false);

      expect(GameState.soundEnabled, isFalse);
      expect(GameState.soundNotifier.value, isFalse);
      expect(GameFeedback.soundEnabled, isFalse);

      GameState.setSoundEnabled(true);

      expect(GameState.soundEnabled, isTrue);
      expect(GameFeedback.soundEnabled, isTrue);
    });

    test('persists with the per-user progress', () async {
      await GameState.loadProgress('user_sound');
      GameState.setSoundEnabled(false);
      await GameState.saveProgress();

      // Reîncărcarea simulează un restart al aplicației
      await GameState.loadProgress('user_sound');
      expect(GameState.soundEnabled, isFalse);
      expect(GameFeedback.soundEnabled, isFalse);
    });

    test('defaults to on when the save predates the setting', () async {
      await GameState.loadProgress('user_legacy');
      GameState.setSoundEnabled(false);
      await GameState.saveProgress();

      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString('game_progress_user_legacy') ?? '';
      final data = Map<String, dynamic>.from(
        jsonDecode(json) as Map<String, dynamic>,
      );
      data.remove('soundEnabled');
      await prefs.setString(
        'game_progress_user_legacy',
        jsonEncode(data),
      );

      await GameState.loadProgress('user_legacy');
      expect(GameState.soundEnabled, isTrue);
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

  group('Sound toggle in the header', () {
    testWidgets('shows the on icon and mutes on tap', (tester) async {
      await tester.pumpWidget(
        _wrap(const GameHeader(selectedIngredientCount: 0)),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.volume_up), findsOneWidget);
      expect(GameState.soundEnabled, isTrue);

      await tester.tap(find.byIcon(Icons.volume_up));
      await tester.pumpAndSettle();

      expect(GameState.soundEnabled, isFalse);
      expect(find.byIcon(Icons.volume_off), findsOneWidget);
    });

    testWidgets('tapping again unmutes with a tap event', (tester) async {
      GameState.setSoundEnabled(false);

      final events = <String>[];
      GameFeedback.eventSink = events.add;

      await tester.pumpWidget(
        _wrap(const GameHeader(selectedIngredientCount: 0)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.volume_off));
      await tester.pumpAndSettle();

      expect(GameState.soundEnabled, isTrue);
      expect(events, contains('tap'));
    });
  });

  group('Tap sound on buttons', () {
    testWidgets('buying in the shop fires the tap event', (tester) async {
      GameState.addCoins(500);

      final events = <String>[];
      GameFeedback.eventSink = events.add;

      await tester.pumpWidget(
        _wrap(
          MaterialApp(
            theme: GameTheme.themeData,
            home: const ShopScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('150').first);
      await tester.pumpAndSettle();

      expect(events, contains('tap'));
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
