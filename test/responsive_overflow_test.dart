import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/models/user.dart';
import 'package:flutter_application_cooklogic/screens/add_recipe_screen.dart';
import 'package:flutter_application_cooklogic/screens/ingredients_screen.dart';
import 'package:flutter_application_cooklogic/screens/profile_screen.dart';
import 'package:flutter_application_cooklogic/screens/recipes_screen.dart';
import 'package:flutter_application_cooklogic/theme/game_theme.dart';
import 'package:flutter_application_cooklogic/utils/app_localization.dart';
import 'package:flutter_application_cooklogic/utils/game_state.dart';
import 'package:flutter_application_cooklogic/widgets/game_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _phoneSize = Size(360, 800);
const _locales = <String>[englishLocale, romanianLocale];

/// Înfășoară [home] într-un MaterialApp cu text mărit (scalare 1.3×).
Widget _phoneApp(Widget home) {
  return MaterialApp(
    theme: GameTheme.themeData,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(1.3),
      ),
      child: child!,
    ),
    home: home,
  );
}

/// Înregistrează un test care verifică că ecranul [name] încape pe lățimea
/// unui telefon, în localizarea [locale], fără erori de overflow.
void _testScreenFits(
  String name,
  String locale,
  Widget Function() buildScreen, {
  Future<void> Function(WidgetTester tester)? afterPump,
}) {
  testWidgets('$name fits a phone width with enlarged text ($locale)', (
    tester,
  ) async {
    await AppLocalization.setLocale(locale);
    await tester.binding.setSurfaceSize(_phoneSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(_phoneApp(buildScreen()));
    await tester.pump();
    if (afterPump != null) {
      await afterPump(tester);
      await tester.pump();
    }

    expect(tester.takeException(), isNull);
  });
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    GameState.reset();
    await AppLocalization.load();
  });

  tearDown(() {
    GameState.reset();
    GameTheme.syncLevel(1);
  });

  for (final locale in _locales) {
    _testScreenFits(
      'game header',
      locale,
      () => const Scaffold(body: GameHeader(selectedIngredientCount: 0)),
    );

    _testScreenFits(
      'ingredients screen',
      locale,
      () => Scaffold(
        body: IngredientsScreen(
          selectedIngredientIds: const <String>[],
          onIngredientsChanged: (_) {},
          onCookWithIngredient: (_) {},
        ),
      ),
    );

    _testScreenFits(
      'recipes screen',
      locale,
      () => Scaffold(
        body: RecipesScreen(
          selectedIngredientIds: SampleData.ingredients
              .take(2)
              .map((ingredient) => ingredient.id)
              .toList(),
        ),
      ),
    );

    _testScreenFits(
      'profile recipe card',
      locale,
      () => ProfileScreen(
        user: User(
          id: 'phone-test-user',
          name: 'Cook',
          recipeIds: <String>[SampleData.recipes.first.id],
        ),
      ),
    );

    _testScreenFits(
      'add recipe ingredient fields',
      locale,
      () => const AddRecipeScreen(userId: 'phone-test-user'),
      afterPump: (tester) async {
        final addIngredientLabel = locale == romanianLocale
            ? 'Adaugă ingredient'
            : 'Add Ingredient';
        await tester.tap(find.text(addIngredientLabel));
        await tester.pumpAndSettle();
      },
    );
  }
}
