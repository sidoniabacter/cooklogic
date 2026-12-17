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

  /// Nivel urcat: chime + vibrație medie.
  static void levelUp() => _fire(GameFeedbackEvent.levelUp, HapticFeedback.mediumImpact);

  /// Achievement deblocat: chime + vibrație ușoară.
  static void achievementUnlocked() =>
      _fire(GameFeedbackEvent.achievementUnlocked, HapticFeedback.lightImpact);

  /// Potrivire perfectă: chime + vibrație ușoară.
  static void perfectMatch() =>
      _fire(GameFeedbackEvent.perfectMatch, HapticFeedback.lightImpact);

  /// Declanșează un eveniment: notifică sink-ul de test sau redă sunetul și
  /// haptica reale, ignorând orice eroare de platformă.
  static void _fire(String event, Future<void> Function() haptic) {
    final sink = eventSink;
    if (sink != null) {
      sink(event);
      return;
    }

    // Haptica, constructorul AudioPlayer și redarea pot arunca erori
    // asincrone (web, teste, dispozitive fără audio); zona păzită le
    // înghite pe toate.
    runZonedGuarded(() {
      unawaited(haptic());

      final player = _player ??= AudioPlayer();
      unawaited(
        player.stop().then((_) => player.play(AssetSource('sounds/chime.wav'))),
      );
    }, (_, _) {});
  }
}
