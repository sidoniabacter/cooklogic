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

  // Destul de lată pentru ca bannerele cu fontul de test să încapă, destul
  // de înaltă pentru ca conținutul să depășească și să poată fi derulat.
  const surface = Size(700, 900);

  // Destul de mică pentru ca formularele de login și adăugare rețetă să
  // depășească și să poată fi derulate efectiv (la înălțimea întreagă ambele
  // încap și nu este nimic de mutat).
  const formSurface = Size(700, 480);

  // Fără ingrediente, pragul de potrivire de 50% ascunde toate rețetele și
  // lista nu are ce să deruleze, așa că testele selectează totul.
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

    // Derulantul listei ecranului: vertical și atașat la un controller
    // (dropdown-urile și câmpul de căutare au și ele derulante proprii).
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

    // Derulează întâi, pentru ca o operațiune fără efect să poată fi detectată.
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

    // Derulează întâi, pentru ca o operațiune fără efect să poată fi detectată.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));

    // Atinge câmpul de titlu: cursorul este acum într-un câmp de text, așa
    // că săgețile îi aparțin și nu trebuie să deruleze formularul. Formularul
    // a fost derulat mai întâi în jos, așa că câmpul este adus înapoi în
    // vizibilitate înainte de atingere; atingerea însăși poate derula din
    // nou formularul pentru a arăta câmpul, așa că linia de referință este
    // luată după atingere, nu înainte.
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

    // Atingerea însăși poate derula din nou formularul pentru a arăta
    // câmpul, așa că linia de referință este luată după atingere, nu înainte.
    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    final beforeTyping = controller.offset;

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();

    expect(controller.offset, beforeTyping);
  });
}
