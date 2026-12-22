// Teste widget și unitare pentru magazinul de monede, titlurile de bucătar
// și reflectorul de rețete seasonale.
//
// Monedele sunt o nouă monedă cosmetică, câștigată alături de XP; magazinul
// vinde skin-uri de frigider, pălării și un stil de magnet; cipul seasonal
// de pe pagina de start deschide o listă de rețete seasonale.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/screens/seasonal_screen.dart';
import 'package:flutter_application_cooklogic/screens/shop_screen.dart';
import 'package:flutter_application_cooklogic/screens/start_page.dart';
import 'package:flutter_application_cooklogic/theme/game_theme.dart';
import 'package:flutter_application_cooklogic/utils/game_state.dart';
import 'package:flutter_application_cooklogic/widgets/game_header.dart';
import 'package:flutter_application_cooklogic/widgets/visual_fridge.dart';

/// Înfășoară [child] într-un MaterialApp cu tema jocului și rute opționale.
Widget _wrap(Widget child, {Map<String, WidgetBuilder> routes = const {}}) {
  return MaterialApp(theme: GameTheme.themeData, home: child, routes: routes);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GameState.reset();
  });

  tearDown(() {
    GameTheme.syncLevel(1);
  });

  group('Chef titles', () {
    test('maps levels to titles in the rank tiers', () {
      expect(GameState.chefTitleFor(1), 'Novice Chopper');
      expect(GameState.chefTitleFor(4), 'Novice Chopper');
      expect(GameState.chefTitleFor(5), 'Junior Cook');
      expect(GameState.chefTitleFor(9), 'Junior Cook');
      expect(GameState.chefTitleFor(10), 'Line Cook');
      expect(GameState.chefTitleFor(19), 'Line Cook');
      expect(GameState.chefTitleFor(20), 'Sous Chef');
      expect(GameState.chefTitleFor(29), 'Sous Chef');
      expect(GameState.chefTitleFor(30), 'Head Chef');
      expect(GameState.chefTitleFor(99), 'Head Chef');
    });

    test('the current title follows the loaded level', () {
      expect(GameState.chefTitle, 'Novice Chopper');
      GameTheme.syncLevel(5);
      // Titlul citește nivelul din GameState, nu paleta activă
      expect(GameState.chefTitle, 'Novice Chopper');
    });
  });

  group('Coins', () {
    test('addCoins and spendCoins change the balance with guards', () {
      GameState.addCoins(100);
      expect(GameState.coins, 100);

      // Sumele negative sau nule nu schimbă nimic
      GameState.addCoins(0);
      GameState.addCoins(-5);
      expect(GameState.coins, 100);

      expect(GameState.spendCoins(40), isTrue);
      expect(GameState.coins, 60);

      // Nu se poate cheltui mai mult decât există
      expect(GameState.spendCoins(61), isFalse);
      expect(GameState.coins, 60);
    });

    test('coins persist with the per-user progress', () async {
      await GameState.loadProgress('coins_user');
      GameState.addCoins(300);
      await GameState.saveProgress();

      // Reîncărcarea simulează un restart al aplicației
      await GameState.loadProgress('coins_user');
      expect(GameState.coins, 300);
    });

    test('old saves without a coins key load with zero coins', () async {
      // Progres salvat înainte de feature: doar cheile vechi
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'game_progress_legacy_user',
        '{"points":100,"level":2,"unlockedAchievements":[],"completedRecipes":[]}',
      );

      await GameState.loadProgress('legacy_user');
      expect(GameState.coins, 0);
      expect(GameState.isItemPurchased('skin_mint'), isFalse);
    });
  });

  group('Shop purchases', () {
    test('purchase fails without enough coins and succeeds with them', () {
      expect(GameState.purchaseItem('skin_mint'), isFalse);
      expect(GameState.isItemPurchased('skin_mint'), isFalse);

      GameState.addCoins(150);
      expect(GameState.purchaseItem('skin_mint'), isTrue);
      expect(GameState.isItemPurchased('skin_mint'), isTrue);
      expect(GameState.coins, 0);

      // Nu se cumpără de două ori
      GameState.addCoins(150);
      expect(GameState.purchaseItem('skin_mint'), isFalse);
      expect(GameState.coins, 150);
    });

    test('the classic skin is always owned and equipping switches skins', () {
      expect(GameState.isItemPurchased('skin_classic'), isTrue);
      expect(GameState.equippedFridgeSkinId, 'skin_classic');

      GameState.addCoins(350);
      GameState.purchaseItem('skin_sky');
      GameState.equipItem('skin_sky');
      expect(GameState.equippedFridgeSkinId, 'skin_sky');

      // Înapoi la clasic prin echiparea lui
      GameState.equipItem('skin_classic');
      expect(GameState.equippedFridgeSkinId, 'skin_classic');
    });

    test('rank skins have no level restriction and keep their colors', () {
      // Fără monede nu se poate cumpăra niciun skin de rang
      expect(GameState.purchaseItem('skin_sunset'), isFalse);

      GameState.addCoins(600); // 150 + 200 + 250
      expect(GameState.purchaseItem('skin_sunset'), isTrue);
      expect(GameState.purchaseItem('skin_tomato'), isTrue);
      expect(GameState.purchaseItem('skin_gold'), isTrue);
      expect(GameState.coins, 0);

      // La rang înalt (paleta Saffron Gold) se poate echipa skinul portocaliu
      GameTheme.syncLevel(30);
      GameState.equipItem('skin_sunset');
      expect(GameState.equippedFridgeSkinId, 'skin_sunset');
      GameState.equipItem('skin_gold');
      expect(GameState.equippedFridgeSkinId, 'skin_gold');
    });

    test('hats toggle between equipped and unequipped', () {
      GameState.addCoins(500);
      GameState.purchaseItem('hat_gold');

      GameState.equipItem('hat_gold');
      expect(GameState.equippedHatId, 'hat_gold');

      GameState.equipItem('hat_gold');
      expect(GameState.equippedHatId, isNull);
    });

    test('cosmetics cannot be equipped without owning them', () {
      GameState.equipItem('hat_toque');
      expect(GameState.equippedHatId, isNull);
    });

    test('purchases and equipment persist with the progress', () async {
      await GameState.loadProgress('shop_user');
      GameState.addCoins(270);
      GameState.purchaseItem('magnet_star');
      GameState.equipItem('magnet_star');
      await GameState.saveProgress();

      await GameState.loadProgress('shop_user');
      expect(GameState.isItemPurchased('magnet_star'), isTrue);
      expect(GameState.equippedMagnetStyleId, 'magnet_star');
      expect(GameState.coins, 150); // 270 - 120
    });
  });

  group('ShopScreen', () {
    testWidgets('lists the catalog with the coin balance', (tester) async {
      GameState.addCoins(75);

      // Catalogul are mai multe articole: ecran de test înalt, ca să fie
      // construite toate cărțile din ListView.builder
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(const ShopScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Cosmetic Shop'), findsOneWidget);
      expect(find.text('Your coins'), findsOneWidget);
      expect(find.text('75'), findsOneWidget);
      expect(find.text('Classic Fridge'), findsOneWidget);
      expect(find.text('Chef Toque'), findsOneWidget);
      expect(find.text('Star Magnets'), findsOneWidget);
    });

    testWidgets('buying a hat shows it as equipped afterwards', (
      tester,
    ) async {
      GameState.addCoins(500);

      // Ecran de test înalt, ca să fie construite toate articolele catalogului
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(const ShopScreen()));
      await tester.pumpAndSettle();

      // Butonul de cumpărare al pălăriei, izolat pe cardul ei (prețul 250
      // apare și la Saffron Gold Shelf); pomparea manuală lasă SnackBar-ul
      // de confirmare să se închidă singur
      final toqueCard = find.ancestor(
        of: find.text('Chef Toque'),
        matching: find.byType(Container),
      );
      await tester.tap(
        find.descendant(of: toqueCard, matching: find.text('250')),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(GameState.equippedHatId, isNull); // cumpărat, nu echipat
      expect(find.text('Equip'), findsOneWidget);

      // Echiparea pălăriei cumpărate
      await tester.tap(find.text('Equip'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(GameState.equippedHatId, 'hat_toque');
      expect(find.text('Unequip'), findsOneWidget);

      // Dezechipare
      await tester.tap(find.text('Unequip'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(GameState.equippedHatId, isNull);
      expect(find.text('Equip'), findsWidgets);
    });
  });

  group('Coin badge in the header', () {
    testWidgets('shows the balance and opens the shop on tap', (tester) async {
      GameState.addCoins(42);

      await tester.pumpWidget(
        _wrap(
          const GameHeader(selectedIngredientCount: 0),
          routes: {'/shop': (context) => const ShopScreen()},
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('42'), findsOneWidget);
      expect(find.text('Novice Chopper'), findsOneWidget);

      await tester.tap(find.byTooltip('Your coins — tap to open the shop'));
      await tester.pumpAndSettle();

      expect(find.byType(ShopScreen), findsOneWidget);
    });

    testWidgets('the equipped hat appears next to the level', (tester) async {
      GameState.addCoins(250);
      GameState.purchaseItem('hat_toque');
      GameState.equipItem('hat_toque');

      await tester.pumpWidget(
        _wrap(const GameHeader(selectedIngredientCount: 0)),
      );
      await tester.pumpAndSettle();

      expect(find.text('👨‍🍳'), findsOneWidget);
    });
  });

  group('Fridge skin cosmetics', () {
    testWidgets('the equipped skin recolors the shelf lines', (tester) async {
      bool hasShelfColor(Color color) {
        return tester
            .widgetList<Container>(find.byType(Container))
            .any((container) {
          final decoration = container.decoration;
          return decoration is BoxDecoration && decoration.color == color;
        });
      }

      // Înainte de skin: rafturile folosesc portocaliul implicit
      await tester.pumpWidget(
        _wrap(
          VisualFridge(
            selectedIngredientIds: const [],
            onIngredientRemoved: (_) {},
            onCookWithIngredient: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(hasShelfColor(GameTheme.orange200), isTrue);
      expect(hasShelfColor(const Color(0xFF66BB6A)), isFalse);

      // Cumpărăm și echipăm skinul mentă
      GameState.addCoins(150);
      GameState.purchaseItem('skin_mint');
      GameState.equipItem('skin_mint');

      await tester.pumpWidget(
        _wrap(
          VisualFridge(
            selectedIngredientIds: const [],
            onIngredientRemoved: (_) {},
            onCookWithIngredient: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(hasShelfColor(const Color(0xFF66BB6A)), isTrue);
      expect(hasShelfColor(GameTheme.orange200), isFalse);
    });

    test('rank skins resolve to the rank palette colors', () {
      expect(GameTheme.fridgeSkinFor('skin_sunset'), [
        const Color(0xFFFF6B35),
        const Color(0xFFFFF8E1),
      ]);
      expect(GameTheme.fridgeSkinFor('skin_tomato'), [
        const Color(0xFFE53935),
        const Color(0xFFFFF3F2),
      ]);
      expect(GameTheme.fridgeSkinFor('skin_gold'), [
        const Color(0xFFEFB000),
        const Color(0xFFFFFDF2),
      ]);
      // Clasicul nu are culori fixe: urmează paleta rangului activ
      expect(GameTheme.fridgeSkinFor('skin_classic'), isNull);
    });

    testWidgets('a lower-rank skin keeps its colors at a high rank', (
      tester,
    ) async {
      bool hasShelfColor(Color color) {
        return tester
            .widgetList<Container>(find.byType(Container))
            .any((container) {
          final decoration = container.decoration;
          return decoration is BoxDecoration && decoration.color == color;
        });
      }

      // Rang înalt: paleta activă este Saffron Gold
      GameTheme.syncLevel(30);
      GameState.addCoins(150);
      GameState.purchaseItem('skin_sunset');
      GameState.equipItem('skin_sunset');

      await tester.pumpWidget(
        _wrap(
          VisualFridge(
            selectedIngredientIds: const [],
            onIngredientRemoved: (_) {},
            onCookWithIngredient: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Rafturile rămân portocalii (skinul echipat), nu devin aurii (rangul)
      expect(hasShelfColor(const Color(0xFFFF6B35)), isTrue);
      expect(hasShelfColor(GameTheme.orange200), isFalse);
    });
  });

  group('Seasonal spotlight', () {
    test('maps seasons to existing recipes and skips unknown ids', () {
      expect(
        SampleData.recipesForSeason('autumn').map((r) => r.id),
        containsAll(['apple_pie', 'beef_stew']),
      );
      expect(SampleData.recipesForSeason('winter'), isNotEmpty);
      expect(SampleData.recipesForSeason('unknown_season'), isEmpty);
    });

    test('every seasonal recipe id exists in the catalog', () {
      for (final entry in SampleData.seasonalRecipeIds.entries) {
        for (final id in entry.value) {
          expect(
            SampleData.findRecipeById(id),
            isNotNull,
            reason: '${entry.key} lists unknown recipe $id',
          );
        }
      }
    });

    testWidgets('the seasonal screen lists the season recipes', (
      tester,
    ) async {
      await tester.pumpWidget(_wrap(const SeasonalScreen(seasonKey: 'autumn')));
      await tester.pumpAndSettle();

      expect(find.text('Autumn Harvest recipes'), findsOneWidget);
      expect(find.text('Apple Pie'), findsOneWidget);
      expect(find.text('Beef Stew'), findsOneWidget);
      expect(find.textContaining('min · serves'), findsWidgets);
    });

    testWidgets('tapping a recipe opens the detail screen', (tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(const SeasonalScreen(seasonKey: 'winter')));
      await tester.pumpAndSettle();

      await tester.tap(find.text("Easy Shepherd's Pie"));
      await tester.pumpAndSettle();

      expect(find.text("Easy Shepherd's Pie"), findsWidgets);
      expect(find.text('Match'), findsOneWidget);
    });

    testWidgets('the start page chip opens the seasonal screen', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const StartPage(),
          routes: {
            '/seasonal': (context) => SeasonalScreen(
              seasonKey:
                  ModalRoute.of(context)!.settings.arguments as String? ??
                  'winter',
            ),
          },
        ),
      );
      await tester.pumpAndSettle();

      // Decembrie: cipul de iarnă
      await tester.tap(find.text('Cozy Winter'));
      await tester.pumpAndSettle();

      expect(find.byType(SeasonalScreen), findsOneWidget);
      expect(find.text('Cozy Winter recipes'), findsOneWidget);
    });
  });
}
