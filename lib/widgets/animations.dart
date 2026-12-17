import 'package:material_ui/material_ui.dart';

import '../utils/game_feedback.dart';

/// Animări partajate pentru aplicație: apăsare, pop la schimbare și
/// apariție eșalonată. Toate sunt animații unice (fără buclă infinită),
/// ca testele cu pumpAndSettle să se termine întotdeauna.

/// Efect de apăsare: copilul se micșorează ușor cât timp degetul/cursorul
/// e apăsat peste el și revine la dimensiune la eliberare.
///
/// Folosește Listener (evenimente brute de pointer), deci nu participă la
/// arena de gesturi și nu întrerupe butoanele sau cardurile din interior.
class PressableScale extends StatefulWidget {
  final Widget child;

  /// Scalarea aplicată cât timp widget-ul e apăsat.
  final double pressedScale;

  const PressableScale({
    super.key,
    required this.child,
    this.pressedScale = 0.96,
  });

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<PressableScale> createState() => _PressableScaleState();
}

/// Clasa _PressableScaleState encapsulează datele sau comportamentul asociat
/// acestei entități.
class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    return Listener(
      onPointerUp: (_) {
        setState(() => _pressed = false);
        // Click scurt la orice element apăsabil care folosește acest wrapper
        GameFeedback.tap();
      },
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Face copilul să "sară" (scale de sus în jos) ori de câte ori valoarea
/// `trigger` se schimbă între reconstrucții. La prima construcție nu sare.
class PopOnChange extends StatefulWidget {
  final int trigger;

  final Widget child;

  /// Scala de la care pornește săritura (1.0 = mărimea normală).
  final double scaleFrom;

  const PopOnChange({
    super.key,
    required this.trigger,
    required this.child,
    this.scaleFrom = 1.4,
  });

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<PopOnChange> createState() => _PopOnChangeState();
}

/// Clasa _PopOnChangeState encapsulează datele sau comportamentul asociat
/// acestei entități.
class _PopOnChangeState extends State<PopOnChange> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  /// Inițializează starea widget-ului și resursele necesare.
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scale = Tween<double>(begin: widget.scaleFrom, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    // Pornește la capătul animației (scala 1.0): fără o schimbare de
    // trigger copilul stă la mărimea normală
    _controller.value = 1.0;
  }

  @override
  /// Reacționează la modificarea proprietăților widget-ului.
  void didUpdateWidget(PopOnChange oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger != widget.trigger) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}

/// Apariție eșalonată: copilul alunecă de jos în sus la prima construcție,
/// cu o întârziere proporțională cu `index` (limitată de `maxSteps`).
///
/// Întârzierea e implementată ca Interval în interiorul controller-ului,
/// nu cu Future.delayed — deci pomparea cadrelor (pumpAndSettle) așteaptă
/// mereu până la terminarea completă și nu rămân timere în așteptare.
///
/// Nu folosește fade (opacitate 0), pentru că un copil invizibil la momentul
/// construirii nu ar putea fi atins (hit-test) imediat în teste.
class StaggeredEntrance extends StatefulWidget {
  /// Poziția elementului în listă; decide întârzierea pornirii.
  final int index;

  final Widget child;

  /// Durata alunecării propriu-zise.
  final Duration duration;

  /// Întârzierea adăugată pentru fiecare pas de index.
  final Duration stepDelay;

  /// Numărul maxim de pași de întârziere (elementele de după ultimul pas
  /// pornesc odată cu el, ca listele lungi să nu pară lente).
  final int maxSteps;

  /// Cât de jos pleacă copilul, ca fracție din înălțimea proprie.
  final double offset;

  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.duration = const Duration(milliseconds: 350),
    this.stepDelay = const Duration(milliseconds: 45),
    this.maxSteps = 8,
    this.offset = 0.12,
  });

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

/// Clasa _StaggeredEntranceState encapsulează datele sau comportamentul
/// asociat acestei entități.
class _StaggeredEntranceState extends State<StaggeredEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;

  @override
  /// Inițializează starea widget-ului și resursele necesare.
  void initState() {
    super.initState();
    final steps = widget.index.clamp(0, widget.maxSteps);
    final total = widget.duration + widget.stepDelay * steps;
    _controller = AnimationController(vsync: this, duration: total);

    final delayMicros = widget.stepDelay * steps;
    final beginAt = total.inMicroseconds == 0
        ? 0.0
        : delayMicros.inMicroseconds / total.inMicroseconds;

    _slide =
        Tween<Offset>(
          begin: Offset(0, widget.offset),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(beginAt, 1.0, curve: Curves.easeOutCubic),
          ),
        );

    _controller.forward();
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    return SlideTransition(position: _slide, child: widget.child);
  }
}
