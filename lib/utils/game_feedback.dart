import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Numele evenimentelor de feedback trimise prin [GameFeedback.eventSink].
abstract final class GameFeedbackEvent {
  /// Jucătorul a urcat un nivel.
  static const levelUp = 'levelUp';

  /// Un achievement (insignă) a fost deblocat.
  static const achievementUnlocked = 'achievementUnlocked';

  /// Rețeta deschisă are toate ingredientele selectate (potrivire perfectă).
  static const perfectMatch = 'perfectMatch';

  /// Apăsare pe un buton obișnuit (click scurt, fără haptică).
  static const tap = 'tap';
}

/// Efecte sonore și haptice pentru momentele cheie ale jocului.
///
/// Toate apelurile trec printr-un singur player și sunt sigure: pe web sau în
/// teste, unde redarea audio nu este disponibilă, erorile sunt ignorate și
/// aplicația continuă normal. Testele pot intercepta evenimentele prin
/// [eventSink] în loc să asculte sunetul real.
abstract final class GameFeedback {
  /// Playerul partajat; se creează leneș la primul sunet redat.
  static AudioPlayer? _player;

  /// Cârlig pentru teste: primește numele evenimentului declanșat.
  /// Când este nenul, sunetul și haptica reale sunt sărite.
  static void Function(String event)? eventSink;

  /// Comutator de sunet, sincronizat de GameState cu setarea persistată.
  /// Când este fals, evenimentele se raportează în continuare (teste), dar
  /// nu se mai redă niciun sunet și nu se mai vibrează.
  static bool soundEnabled = true;

  /// Apăsare de buton: click scurt, fără vibrație.
  static void tap() => _fire(GameFeedbackEvent.tap, null);

  /// Nivel urcat: chime + vibrație medie.
  static void levelUp() =>
      _fire(GameFeedbackEvent.levelUp, HapticFeedback.mediumImpact);

  /// Achievement deblocat: chime + vibrație ușoară.
  static void achievementUnlocked() =>
      _fire(GameFeedbackEvent.achievementUnlocked, HapticFeedback.lightImpact);

  /// Potrivire perfectă: chime + vibrație ușoară.
  static void perfectMatch() =>
      _fire(GameFeedbackEvent.perfectMatch, HapticFeedback.lightImpact);

  /// Declanșează un eveniment: notifică sink-ul de test sau redă sunetul și
  /// haptica reale, ignorând orice eroare de platformă. [haptic] poate fi
  /// null pentru evenimentele fără vibrație (tap-ul de buton).
  static void _fire(String event, Future<void> Function()? haptic) {
    final sink = eventSink;
    if (sink != null) {
      sink(event);
      return;
    }

    if (!soundEnabled) return;

    // Haptica, constructorul AudioPlayer și redarea pot arunca erori
    // asincrone (web, teste, dispozitive fără audio); zona păzită le
    // înghite pe toate.
    runZonedGuarded(() {
      if (haptic != null) unawaited(haptic());

      final player = _player ??= AudioPlayer();
      unawaited(
        player.stop().then(
          (_) => player.play(
            AssetSource(
              event == GameFeedbackEvent.tap
                  ? 'sounds/tap.wav'
                  : 'sounds/chime.wav',
            ),
          ),
        ),
      );
    }, (_, _) {});
  }
}
