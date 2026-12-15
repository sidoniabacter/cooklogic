import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Mixin for screens whose content scrolls with the arrow keys without the
/// screen holding the focus.
///
/// Registers a global HardwareKeyboard handler (call
/// [registerArrowKeyScrolling] in initState and [unregisterArrowKeyScrolling]
/// in dispose). Each mapped key scrolls its controller with a fixed step,
/// clamped to the scroll range; keys without a usable target are not
/// consumed, so other handlers keep seeing them.
///
/// Screens that host text fields bind the field's FocusNode with
/// [bindInputFocusNode]: while the user deliberately works in that field
/// (tapped into it and has not tapped elsewhere since), the arrows are left
/// to the text cursor. The flag-based guard is deliberate — the framework
/// can move the primary focus into a field on its own, which must not count
/// as "the user is typing".
mixin ArrowKeyScrolling<T extends StatefulWidget> on State<T> {
  final Map<LogicalKeyboardKey, ScrollController> _arrowScrollTargets = {};
  final Map<LogicalKeyboardKey, double> _arrowScrollSteps = {};

  FocusNode? _inputFocusNode;
  bool _inputIntentionalFocus = false;

  /// Whether this screen is on screen and should react to the arrow keys.
  /// Screens hosted in an IndexedStack set this when their tab is selected;
  /// full-screen routes can leave it true and rely on the route check.
  bool arrowKeysActive = true;

  /// Deltas for each arrow key. Left/Up scroll backwards, Right/Down
  /// forwards, using each target's registered step.
  static const double _defaultStep = 150.0;

  /// Registers the global key handler. Call from initState.
  void registerArrowKeyScrolling() {
    HardwareKeyboard.instance.addHandler(_handleArrowKeyEvent);
  }

  /// Removes the global key handler. Call from dispose.
  void unregisterArrowKeyScrolling() {
    HardwareKeyboard.instance.removeHandler(_handleArrowKeyEvent);
  }

  /// Makes [key] scroll [controller] by [step] pixels per press.
  void mapArrowKeyToScrollable(
    LogicalKeyboardKey key,
    ScrollController controller, {
    double step = _defaultStep,
  }) {
    _arrowScrollTargets[key] = controller;
    _arrowScrollSteps[key] = step;
  }

  /// Lets the mixin hand the arrows to the text cursor while the user
  /// deliberately works in the field owning [node].
  void bindInputFocusNode(FocusNode node) {
    _inputFocusNode?.removeListener(_onInputFocusChanged);
    _inputFocusNode = node;

    node.addListener(_onInputFocusChanged);
  }

  /// Detaches the bound field. Call before disposing the node.
  void unbindInputFocusNode() {
    _inputFocusNode?.removeListener(_onInputFocusChanged);
    _inputFocusNode = null;
    _inputIntentionalFocus = false;
  }

  void _onInputFocusChanged() {
    if (!(_inputFocusNode?.hasFocus ?? false)) {
      _inputIntentionalFocus = false;
    }
  }

  /// The screen's field should call this on tap to enter "typing" mode.
  void onInputFieldTapped() {
    _inputIntentionalFocus = true;
  }

  /// The screen's field should call this when a tap lands outside it.
  void onInputFieldTapOutside(PointerDownEvent event) {
    _inputIntentionalFocus = false;
  }

  bool _handleArrowKeyEvent(KeyEvent event) {
    if (!arrowKeysActive) return false;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
    // Only react when this screen is actually the one on top.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    // While the user deliberately works in the bound field, leave the
    // arrows to the text cursor.
    if (_inputIntentionalFocus && (_inputFocusNode?.hasFocus ?? false)) {
      return false;
    }
    // Forms that never bind a field (Add Recipe, Login) still need the
    // arrows handed to the text cursor whenever one holds the primary
    // focus, so they get an automatic check: the focus node sits on a Focus
    // widget, so the editable text is found via the ancestor chain, not the
    // node's own context. Screens that DO bind a field manage this
    // themselves with the flag above — the flag is more precise, because
    // the field can keep the primary focus after the user taps elsewhere
    // (e.g. onto a chip) and the arrows must scroll again then.
    if (_inputFocusNode == null) {
      final focusContext = FocusManager.instance.primaryFocus?.context;
      if (focusContext != null &&
          focusContext.findAncestorStateOfType<EditableTextState>() != null) {
        return false;
      }
    }
    final controller = _arrowScrollTargets[event.logicalKey];
    if (controller == null || !controller.hasClients) return false;
    if (controller.position.maxScrollExtent <= 0) return false;
    final step = _arrowScrollSteps[event.logicalKey] ?? _defaultStep;
    final backwards =
        event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        event.logicalKey == LogicalKeyboardKey.arrowUp;
    final target = (controller.offset + (backwards ? -step : step)).clamp(
      0.0,
      controller.position.maxScrollExtent,
    );

    controller.animateTo(
      target,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
    );
    // Consume the arrows we handled so Flutter's default arrow-key focus
    // traversal cannot move the focus into a text field afterwards.
    return true;
  }
}
