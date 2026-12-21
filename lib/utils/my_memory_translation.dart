import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Oferă o singură cerere simplă de traducere MyMemory pentru textul adăugat
/// de utilizator.
///
/// Traducerile sunt păstrate doar în memorie, pe durata sesiunii. Textul sursă
/// salvat nu este niciodată modificat. Căutările repetate împart o singură
/// cerere, iar eșecurile lasă vizibil textul original. Limita de dimensiune a
/// unei singure cereri la MyMemory este de aproximativ 500 de octeți UTF-8;
/// textul mai lung rămâne neschimbat, în loc să se adauge un sistem de fragmentare.
class MyMemoryTranslation {
  static const int _maxSourceBytes = 500;

  static final ValueNotifier<int> _notifier = ValueNotifier<int>(0);
  static final Map<String, String> _translations = <String, String>{};
  static final Set<String> _requested = <String>{};
  static http.Client _client = http.Client();

  /// Notifică ascultătorii când devine disponibilă o traducere.
  static ValueNotifier<int> get notifier => _notifier;

  /// Întoarce traducerea pentru [targetLocale], sau [source] cât timp cererea
  /// este în așteptare.
  ///
  /// Limba engleză și română sunt detectate cu o mică heuristică, astfel încât
  /// textul românesc să poată fi afișat și în engleză, fără a modifica valoarea salvată.
  static String translate(String source, String targetLocale) {
    if (source.trim().isEmpty ||
        (targetLocale != 'en' && targetLocale != 'ro') ||
        utf8.encode(source).length > _maxSourceBytes) {
      return source;
    }

    final sourceLocale = _detectLocale(source);
    if (sourceLocale == targetLocale) return source;

    final key = '$targetLocale|$source';
    final cached = _translations[key];
    if (cached != null) return cached;

    if (_requested.add(key)) {
      unawaited(_request(source, sourceLocale, targetLocale, key));
    }
    return source;
  }

  /// Estimează limba textului ('ro' sau 'en') după diacritice și cuvinte
  /// românești comune.
  static String _detectLocale(String text) {
    if (RegExp(r'[ăâîșțĂÂÎȘȚ]').hasMatch(text)) return 'ro';
    final romanianWords = RegExp(
      r'\b(si|și|reteta|rețetă|ingrediente|preparare|unt|lapte|oua|ouă|pentru)\b',
      caseSensitive: false,
    );
    return romanianWords.hasMatch(text) ? 'ro' : 'en';
  }

  /// Trimite cererea de traducere la MyMemory și memorează rezultatul în
  /// sesiune; eșecurile sunt ignorate, textul sursă rămânând vizibil.
  static Future<void> _request(
    String source,
    String sourceLocale,
    String targetLocale,
    String key,
  ) async {
    try {
      final uri = Uri.https('api.mymemory.translated.net', '/get', {
        'q': source,
        'langpair': '$sourceLocale|$targetLocale',
      });
      final response = await _client.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return;

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map) return;
      final responseStatus = decoded['responseStatus'];
      if (responseStatus != null && int.tryParse(responseStatus.toString()) != 200) {
        return;
      }

      final responseData = decoded['responseData'];
      if (responseData is! Map) return;
      final translatedText = responseData['translatedText'];
      if (translatedText is! String || translatedText.trim().isEmpty) return;

      _translations[key] = _decodeHtmlEntities(translatedText);
      _notifier.value++;
    } catch (_) {
      // Sursa originală rămâne vizibilă atunci când cererea eșuează.
    }
  }

  /// Înlocuiește clientul HTTP, în principal pentru teste.
  static void setClientForTesting(http.Client? client) {
    _client = client ?? http.Client();
  }

  /// Golește traducerile de sesiune și starea cererilor, în principal pentru teste.
  static void resetForTesting() {
    _translations.clear();
    _requested.clear();
    _notifier.value = 0;
    _client.close();
    _client = http.Client();
  }

  /// Decodifică entitățile HTML (numerice și numite) din textul tradus.
  static String _decodeHtmlEntities(String text) {
    if (!text.contains('&')) return text;
    return text.replaceAllMapped(
      RegExp(r'&(#x[0-9a-fA-F]+|#[0-9]+|[a-zA-Z][a-zA-Z0-9]+);'),
      (match) {
        final entity = match.group(1)!;
        if (entity.startsWith('#x')) {
          final code = int.tryParse(entity.substring(2), radix: 16);
          return code == null ? match.group(0)! : _fromCodePoint(code);
        }
        if (entity.startsWith('#')) {
          final code = int.tryParse(entity.substring(1));
          return code == null ? match.group(0)! : _fromCodePoint(code);
        }
        return _namedEntities[entity] ?? match.group(0)!;
      },
    );
  }

  /// Întoarce caracterul Unicode corespunzător lui [code], sau caracterul de
  /// înlocuire pentru coduri invalide.
  static String _fromCodePoint(int code) {
    if (code <= 0 || code > 0x10FFFF || (code >= 0xD800 && code <= 0xDFFF)) {
      return '\uFFFD';
    }
    return String.fromCharCode(code);
  }

  static const Map<String, String> _namedEntities = <String, String>{
    'amp': '&',
    'lt': '<',
    'gt': '>',
    'quot': '"',
    'apos': "'",
    'nbsp': '\u00A0',
    'copy': '\u00A9',
    'reg': '\u00AE',
    'deg': '°',
    'hellip': '…',
    'mdash': '—',
    'ndash': '–',
    'laquo': '«',
    'raquo': '»',
  };
}
