import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/data/sample_data.dart';
import 'package:flutter_application_cooklogic/screens/add_recipe_screen.dart';
import 'package:flutter_application_cooklogic/screens/login_screen.dart';
import 'package:flutter_application_cooklogic/screens/recipe_detail_screen.dart';
import 'package:flutter_application_cooklogic/screens/recipes_screen.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  // Wide enough that the test-font banners fit, tall enough that the
  // content overflows and can scroll.
  const surface = Size(700, 900);

  // Short enough that the login and add-recipe forms overflow and can
  // actually scroll (at full height both fit and there is nothing to move).
  const formSurface = Size(700, 480);

  // With no ingredients the 50% match threshold hides every recipe and the
  // list has nothing to scroll, so the tests select everything.
  final allIngredientIds = SampleData.ingredients.map((i) => i.id).toList();

  testWidgets('recipes screen: arrow down scrolls the recipe list', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(surface);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RecipesScreen(selectedIngredientIds: allIngredientIds),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The screen's own list scrollable: vertical and controller-attached
    // (dropdowns and the search field have their own scrollables too).
    final scrollable = find.byWidgetPredicate(
      (widget) => widget is Scrollable && widget.axis == Axis.vertical && widget.controller != null,
    );
    final controller = tester.widget<Scrollable>(scrollable.first).controller!;

    expect(controller.offset, 0);
    expect(controller.position.maxScrollExtent, greaterThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
  });

  testWidgets('recipes screen: arrows do not scroll while typing in search', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(surface);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RecipesScreen(selectedIngredientIds: allIngredientIds),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byWidgetPredicate(
      (widget) => widget is Scrollable && widget.axis == Axis.vertical && widget.controller != null,
    );
    final controller = tester.widget<Scrollable>(scrollable.first).controller!;

    // Scroll first so a later no-op is actually detectable.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    final beforeTyping = controller.offset;
    expect(beforeTyping, greaterThan(0));

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();

    expect(controller.offset, beforeTyping);
  });

  testWidgets('recipe detail screen: arrow down scrolls the content', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(surface);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: RecipeDetailScreen(
          recipe: SampleData.recipes.first,
          userIngredientIds: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byWidgetPredicate(
      (widget) => widget is Scrollable && widget.axis == Axis.vertical && widget.controller != null,
    );
    final controller = tester.widget<Scrollable>(scrollable.first).controller!;

    expect(controller.offset, 0);
    expect(controller.position.maxScrollExtent, greaterThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
  });

  testWidgets('add recipe screen: arrow down scrolls the form', (tester) async {
    await tester.binding.setSurfaceSize(formSurface);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AddRecipeScreen(userId: 'u1')),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byWidgetPredicate(
      (widget) => widget is Scrollable && widget.axis == Axis.vertical && widget.controller != null,
    );
    final controller = tester.widget<Scrollable>(scrollable.first).controller!;

    expect(controller.offset, 0);
    expect(controller.position.maxScrollExtent, greaterThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
  });

  testWidgets('add recipe screen: arrows go to the text cursor while typing', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(formSurface);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AddRecipeScreen(userId: 'u1')),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byWidgetPredicate(
      (widget) => widget is Scrollable && widget.axis == Axis.vertical && widget.controller != null,
    );
    final controller = tester.widget<Scrollable>(scrollable.first).controller!;

    // Scroll first so a later no-op is actually detectable.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));

    // Tap the title field: the cursor is in a text field now, so the
    // arrows belong to it and must not scroll the form. The form was
    // scrolled down first, so the field is brought back into view before
    // the tap; the tap itself may re-scroll the form to reveal the field,
    // so the baseline is taken after the tap, not before it.
    await tester.ensureVisible(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    final beforeTyping = controller.offset;

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(controller.offset, beforeTyping);
  });

  testWidgets('login screen: arrow down scrolls the form', (tester) async {
    await tester.binding.setSurfaceSize(formSurface);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoginScreen())),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byWidgetPredicate(
      (widget) => widget is Scrollable && widget.axis == Axis.vertical && widget.controller != null,
    );
    final controller = tester.widget<Scrollable>(scrollable.first).controller!;
    expect(controller.position.maxScrollExtent, greaterThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
  });

  testWidgets('login screen: arrows go to the text cursor while typing', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(formSurface);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: LoginScreen())),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byWidgetPredicate(
      (widget) => widget is Scrollable && widget.axis == Axis.vertical && widget.controller != null,
    );
    final controller = tester.widget<Scrollable>(scrollable.first).controller!;

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));

    // The tap itself may re-scroll the form to reveal the field, so the
    // baseline is taken after the tap, not before it.
    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    final beforeTyping = controller.offset;

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();

    expect(controller.offset, beforeTyping);
  });
}
