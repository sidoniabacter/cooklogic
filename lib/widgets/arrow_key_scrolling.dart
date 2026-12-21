import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Mixin pentru ecranele al căror conținut se derulează cu tastele săgeată,
/// fără ca ecranul să dețină focusul.
///
/// Înregistrează un handler global HardwareKeyboard (apelează
/// [registerArrowKeyScrolling] în initState și [unregisterArrowKeyScrolling]
/// în dispose). Fiecare tastă asociată derulează controller-ul cu un pas
/// fix, limitat la intervalul de derulare; tastele fără o țintă utilizabilă
/// nu sunt consumate, ca să vadă și alte handler-e.
///
/// Ecranele care găzduiesc câmpuri de text își leagă FocusNode-ul câmpului
/// cu [bindInputFocusNode]: cât timp utilizatorul lucrează deliberat în acel
/// câmp (a dat tap în el și nu a dat tap în altă parte de atunci), săgețile
/// sunt lăsate cursorului de text. Garda bazată pe flag e deliberată —
/// framework-ul poate muta singur focusul primar într-un câmp, ceea ce nu
/// trebuie numărat ca „utilizatorul tastează".
mixin ArrowKeyScrolling<T extends StatefulWidget> on State<T> {
  final Map<LogicalKeyboardKey, ScrollController> _arrowScrollTargets = {};
  final Map<LogicalKeyboardKey, double> _arrowScrollSteps = {};

  FocusNode? _inputFocusNode;
  bool _inputIntentionalFocus = false;

  /// Dacă ecranul e afișat și trebuie să reacționeze la tastele săgeată.
  /// Ecranele găzduite într-un IndexedStack setează valoarea când fila lor
  /// e selectată; rutele full-screen pot lăsa true și se bazează pe
  /// verificarea rutei.
  bool arrowKeysActive = true;

  /// Delta de derulare pentru fiecare tastă săgeată. Stânga/Sus derulează
  /// înapoi, Dreapta/Jos înainte, folosind pasul înregistrat al fiecărei
  /// ținte.
  static const double _defaultStep = 150.0;

  /// Înregistrează handler-ul global de taste. Apelează din initState.
  void registerArrowKeyScrolling() {
    HardwareKeyboard.instance.addHandler(_handleArrowKeyEvent);
  }

  /// Îndepărtează handler-ul global de taste. Apelează din dispose.
  void unregisterArrowKeyScrolling() {
    HardwareKeyboard.instance.removeHandler(_handleArrowKeyEvent);
  }

  /// Face ca [key] să deruleze [controller] cu [step] pixeli la fiecare
  /// apăsare.
  void mapArrowKeyToScrollable(
    LogicalKeyboardKey key,
    ScrollController controller, {
    double step = _defaultStep,
  }) {
    _arrowScrollTargets[key] = controller;
    _arrowScrollSteps[key] = step;
  }

  /// Lasă mixin-ul să predea săgețile cursorului de text cât timp
  /// utilizatorul lucrează deliberat în câmpul care deține [node].
  void bindInputFocusNode(FocusNode node) {
    _inputFocusNode?.removeListener(_onInputFocusChanged);
    _inputFocusNode = node;

    node.addListener(_onInputFocusChanged);
  }

  /// Detasează câmpul legat. Apelează înainte de a distruge nodul.
  void unbindInputFocusNode() {
    _inputFocusNode?.removeListener(_onInputFocusChanged);
    _inputFocusNode = null;
    _inputIntentionalFocus = false;
  }

  /// Resetează flag-ul de focus intenționat când câmpul legat își pierde
  /// focusul.
  void _onInputFocusChanged() {
    if (!(_inputFocusNode?.hasFocus ?? false)) {
      _inputIntentionalFocus = false;
    }
  }

  /// Câmpul ecranului trebuie să apeleze metoda la tap, pentru a intra în
  /// modul „tastare".
  void onInputFieldTapped() {
    _inputIntentionalFocus = true;
  }

  /// Câmpul ecranului trebuie să apeleze metoda când un tap cade în afara
  /// lui.
  void onInputFieldTapOutside(PointerDownEvent event) {
    _inputIntentionalFocus = false;
  }

  /// Handler-ul global de taste; întoarce true când a consumat evenimentul.
  bool _handleArrowKeyEvent(KeyEvent event) {
    if (!arrowKeysActive) return false;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return false;
    // Reacționează doar când ecranul acesta e efectiv cel de deasupra.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return false;
    // Cât timp utilizatorul lucrează deliberat în câmpul legat, lasă
    // săgețile cursorului de text.
    if (_inputIntentionalFocus && (_inputFocusNode?.hasFocus ?? false)) {
      return false;
    }
    // Formularele care nu leagă niciun câmp (Add Recipe, Login) au tot
    // nevoie ca săgețile să fie predate cursorului de text ori de câte ori
    // unul deține focusul primar, deci au o verificare automată: nodul de
    // focus stă pe un widget Focus, deci textul editabil e găsit prin
    // lanțul de strămoși, nu prin contextul propriu al nodului. Ecranele
    // care DO leagă un câmp își gestionează singure cazul cu flag-ul de
    // mai sus — flag-ul e mai precis, pentru că câmpul poate păstra focusul
    // primar după ce utilizatorul dă tap în altă parte (de ex. pe un chip),
    // iar atunci săgețile trebuie să deruleze din nou.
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
    // Consumă săgețile gestionate, ca traversarea implicită a focusului cu
    // tastele săgeată a Flutter să nu poată muta focusul într-un câmp de
    // text după aceea.
    return true;
  }
}
