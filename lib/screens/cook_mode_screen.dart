import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../theme/game_theme.dart';
import '../utils/app_localization.dart';
import '../utils/localization_refresh.dart';
import '../utils/content_localization.dart';
import '../utils/game_feedback.dart';
import '../utils/recipe_instructions.dart';
import '../widgets/arrow_key_scrolling.dart';

/// Modul de gătit: afișează instrucțiunile rețetei pas cu pas, cu text mare
/// și un cronometru opțional pe pas, pentru a fi ținut lângă plită.
///
/// Instrucțiunile vin deja modificate de ecranul de detaliu (substituțiile
/// aplicate), ca text simplu; împărțirea în pași e euristică.
class CookModeScreen extends StatefulWidget {
  /// Titlul rețetei, gata de afișare (deja localizat de ecranul de
  /// detalii); nu se mai translate aici pentru a evita dubla traducere.
  final String title;

  /// Instrucțiunile (posibil modificate) care se împart în pași
  final String instructions;

  /// Rețeta canonică, folosită pentru a recalcula conținutul localizat la
  /// schimbarea localei.
  final Recipe? recipe;

  /// Substituenții selectați în RecipeDetailScreen.
  final Set<String> selectedSubstitutes;

  const CookModeScreen({
    super.key,
    required this.title,
    required this.instructions,
    this.recipe,
    this.selectedSubstitutes = const <String>{},
  });

  /// Împarte textul instrucțiunilor în pași.
  ///
  /// Heuristică: dacă textul e numerotat („1. ... 2. ...”), se taie pe
  /// numere; altfel pe propoziții. Un text gol dă un pas unic de start.
  static List<String> splitIntoSteps(String instructions) {
    final trimmed = instructions.trim();
    if (trimmed.isEmpty) return [tr('Start cooking!')];

    final numbered = trimmed
        .split(RegExp(r'(?=(^|\s)\d+\.\s)'))
        .map((step) => step.trim())
        .where((step) => step.isNotEmpty)
        .toList();
    if (numbered.length > 1) return numbered;

    return trimmed
        .split(RegExp(r'(?<=\.)\s+'))
        .map((sentence) => sentence.trim())
        .where((sentence) => sentence.isNotEmpty)
        .toList();
  }

  @override
  /// Creează obiectul de stare asociat acestui widget.
  State<CookModeScreen> createState() => _CookModeScreenState();
}

/// Clasa _CookModeScreenState ține pasul curent și cronometrul de pas.
class _CookModeScreenState extends State<CookModeScreen> with ArrowKeyScrolling<CookModeScreen>,
    LocalizationRefreshMixin<CookModeScreen> {
  late List<String> _steps;
  int _currentStep = 0;

  // Cronometrul de pas: pornește doar la cerere, ca testele care folosesc
  // pumpAndSettle să nu rămână cu un timer activ
  int _elapsedSeconds = 0;
  Timer? _ticker;
  bool _timerRunning = false;

  final ScrollController _scrollController = ScrollController();

  @override
  /// Inițializează starea widget-ului și resursele necesare.
  void initState() {
    super.initState();
    _steps = _buildSteps();

    registerArrowKeyScrolling();

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowDown,
      _scrollController,
      step: 150,
    );

    mapArrowKeyToScrollable(
      LogicalKeyboardKey.arrowUp,
      _scrollController,
      step: 150,
    );
  }

  List<String> _buildSteps() {
    final recipe = widget.recipe;
    final instructions = recipe == null
        ? widget.instructions
        : localizedRecipeInstructions(recipe, widget.selectedSubstitutes);
    return CookModeScreen.splitIntoSteps(instructions);
  }

  String get _displayTitle {
    final recipe = widget.recipe;
    return recipe == null ? widget.title : trRecipeTitle(recipe);
  }

  @override
  void onLocalizationChanged() {
    _steps = _buildSteps();
  }

  @override
  /// Eliberează resursele și ascultătorii folosiți de widget.
  void dispose() {
    _ticker?.cancel();
    unregisterArrowKeyScrolling();
    _scrollController.dispose();
    super.dispose();
  }

  /// Comută cronometrul de pas pornit/oprit
  void _toggleTimer() {
    GameFeedback.tap();
    setState(() {
      if (_timerRunning) {
        _ticker?.cancel();
        _ticker = null;
        _timerRunning = false;
      } else {
        _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
          if (mounted) {
            setState(() => _elapsedSeconds++);
          }
        });
        _timerRunning = true;
      }
    });
  }

  /// Trece la pasul următor, resetând cronometrul
  void _nextStep() {
    GameFeedback.tap();
    if (_currentStep >= _steps.length - 1) return;
    setState(() {
      _currentStep++;
      _resetTimer();
    });
  }

  /// Revine la pasul anterior, resetând cronometrul
  void _previousStep() {
    GameFeedback.tap();
    if (_currentStep == 0) return;
    setState(() {
      _currentStep--;
      _resetTimer();
    });
  }

  /// Oprește cronometrul și îi șterge timpul scurs
  void _resetTimer() {
    _elapsedSeconds = 0;
    _ticker?.cancel();
    _ticker = null;
    _timerRunning = false;
  }

  /// Timpul scurs al pasului, format mm:ss
  String get _elapsedLabel {
    final minutes = _elapsedSeconds ~/ 60;
    final rest = _elapsedSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${rest.toString().padLeft(2, '0')}';
  }

  @override
  /// Construiește și returnează structura widget-ului afișată pe ecran.
  Widget build(BuildContext context) {
    final isLastStep = _currentStep == _steps.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _displayTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr('Step {current} of {total}', {
                    'current': _currentStep + 1,
                    'total': _steps.length,
                  }),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: GameTheme.orange700,
                  ),
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: GameTheme.orange200, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    _steps[_currentStep],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Cronometrul pasului: 00:00 până la pornire
                Center(
                  child: Column(
                    children: [
                      Text(
                        _elapsedLabel,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: GameTheme.orange500,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _toggleTimer,
                        icon: Icon(
                          _timerRunning ? Icons.pause : Icons.play_arrow,
                        ),
                        label: Text(_timerRunning ? tr('Pause timer') : tr('Start timer')),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                if (isLastStep)
                  Text(
                    tr('🎉 Enjoy your meal!'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),

                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _currentStep == 0 ? null : _previousStep,
                      icon: const Icon(Icons.arrow_back),
                      label: Text(tr('Prev')),
                    ),
                    ElevatedButton.icon(
                      onPressed: isLastStep ? null : _nextStep,
                      icon: const Icon(Icons.arrow_forward),
                      label: Text(tr('Next')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
