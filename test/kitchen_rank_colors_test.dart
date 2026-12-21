import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/theme/game_theme.dart';
import 'package:flutter_application_cooklogic/utils/game_state.dart';
import 'package:flutter_application_cooklogic/widgets/game_header.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    GameState.reset();
    GameTheme.syncLevel(GameState.level);
  });

  group('paletteFor level thresholds', () {
    test('levels below 5 keep the Sunset Orange palette', () {
      expect(GameTheme.paletteFor(1).name, 'Sunset Orange');
      expect(GameTheme.paletteFor(4).name, 'Sunset Orange');
    });

    test('levels 5 to 9 use the Basil & Herb palette', () {
      expect(GameTheme.paletteFor(5).name, 'Basil & Herb');
      expect(GameTheme.paletteFor(9).name, 'Basil & Herb');
    });

    test('levels 10 to 19 use the Tomato Harvest palette', () {
      expect(GameTheme.paletteFor(10).name, 'Tomato Harvest');
      expect(GameTheme.paletteFor(19).name, 'Tomato Harvest');
    });

    test('levels 20 to 29 use the Ceramic Tile palette', () {
      expect(GameTheme.paletteFor(20).name, 'Ceramic Tile');
      expect(GameTheme.paletteFor(29).name, 'Ceramic Tile');
    });

    test('levels 30 and above use the Saffron Gold palette', () {
      expect(GameTheme.paletteFor(30).name, 'Saffron Gold');
      expect(GameTheme.paletteFor(100).name, 'Saffron Gold');
    });

    test('the five palettes are distinct', () {
      final names = GameTheme.rankPalettes.map((p) => p.name).toSet();
      expect(names.length, 5);
    });
  });

  group('syncLevel', () {
    test('pointing at a level updates the active palette', () {
      GameTheme.syncLevel(12);
      expect(GameTheme.active.name, 'Tomato Harvest');

      GameTheme.syncLevel(1);
      expect(GameTheme.active.name, 'Sunset Orange');
    });
  });

  group('kitchen rank display in the game header', () {
    testWidgets('level 1 shows the Sunset Orange rank name', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: GameHeader(selectedIngredientCount: 0))),
      );

      expect(find.text('Sunset Orange'), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
    });

    testWidgets('a higher level shows its rank name', (tester) async {
      // Nivelul N costă 1000*N XP cumulat, așa că nivelul 11 necesită 55.000
      GameState.addPoints(55 * 1000); // ajunge la nivelul 11
      GameTheme.syncLevel(GameState.level);

      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: GameHeader(selectedIngredientCount: 0))),
      );

      expect(GameState.level, 11);
      expect(find.text('Tomato Harvest'), findsOneWidget);
      expect(find.text('Level 11'), findsOneWidget);
    });
  });
}
