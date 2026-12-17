import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_cooklogic/screens/ingredients_screen.dart';

void main() {
  // Wide enough that the selected-count banner fits (the test font renders
  // every glyph at full size), narrow enough that the category chips
  // overflow and the bar can scroll.
  const surface = Size(700, 900);

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(surface);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: IngredientsScreen(
              selectedIngredientIds: const [],
              onIngredientsChanged: (_) {},
              onCookWithIngredient: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The horizontal scrollable of the category chip bar, anchored on one of
  /// the chips so the search box's internal text scrollable is not matched.
  Finder chipBar() => find.ancestor(
    of: find.widgetWithText(FilterChip, 'dairy'),
    matching: find.byWidgetPredicate(
      (widget) => widget is Scrollable && widget.axis == Axis.horizontal,
    ),
  );

  /// The vertical scrollable of the whole page (search + chips + list).
  Finder pageScrollable() => find.byWidgetPredicate(
    (widget) => widget is Scrollable && widget.axis == Axis.vertical,
  );

  testWidgets('arrow right scrolls the category chip bar without a prior tap', (
    tester,
  ) async {
    await pumpScreen(tester);
    final controller = tester.widget<Scrollable>(chipBar()).controller!;

    expect(chipBar(), findsOneWidget);
    expect(controller.offset, 0);
    expect(controller.position.maxScrollExtent, greaterThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
  });

  testWidgets('arrow left scrolls the category chip bar back', (tester) async {
    await pumpScreen(tester);
    final controller = tester.widget<Scrollable>(chipBar()).controller!;

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    final afterRight = controller.offset;
    expect(afterRight, greaterThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();

    expect(controller.offset, lessThan(afterRight));
  });

  testWidgets('arrow down scrolls the ingredient list, arrow up scrolls back', (
    tester,
  ) async {
    await pumpScreen(tester);
    final controller = tester.widget<Scrollable>(pageScrollable()).controller!;
    expect(controller.offset, 0);
    expect(controller.position.maxScrollExtent, greaterThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    final afterDown = controller.offset;
    expect(afterDown, greaterThan(0));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();

    expect(controller.offset, lessThan(afterDown));
  });

  testWidgets('arrow keys do not scroll while typing in search', (tester) async {
    await pumpScreen(tester);
    final barController = tester.widget<Scrollable>(chipBar()).controller!;
    final listController = tester.widget<Scrollable>(pageScrollable()).controller!;

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(barController.offset, 0);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();

    expect(barController.offset, 0);
    expect(listController.offset, 0);
  });

  testWidgets('arrows scroll again after tapping a chip while search had focus', (
    tester,
  ) async {
    await pumpScreen(tester);
    final controller = tester.widget<Scrollable>(chipBar()).controller!;

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    // Tapping a chip is outside the search box, so search mode ends even
    // though the field may keep the primary focus.
    await tester.tap(find.widgetWithText(FilterChip, 'dairy'));
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
  });

  testWidgets('arrows still scroll after the focus moved elsewhere', (
    tester,
  ) async {
    await pumpScreen(tester);
    final controller = tester.widget<Scrollable>(chipBar()).controller!;

    // Simulate clicking around the app: the screen no longer holds focus.
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
  });

  testWidgets('mouse wheel over the chip bar scrolls it horizontally', (
    tester,
  ) async {
    await pumpScreen(tester);
    final controller = tester.widget<Scrollable>(chipBar()).controller!;
    final barCenter = tester.getCenter(chipBar());

    // Move a mouse over the bar so the Listener receives pointer signals.
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    pointer.hover(barCenter);
    await tester.pump();

    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 120)));
    await tester.pumpAndSettle();

    expect(controller.offset, greaterThan(0));
  });
}
