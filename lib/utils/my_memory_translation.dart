import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Provides one simple MyMemory translation request for user-added text.
///
/// Translations are kept only in memory for this session. The saved source text
/// is never changed. Repeated lookups share one request, and failures leave the
/// original text visible. MyMemory's single-request size limit is about 500
/// UTF-8 bytes; longer text is left unchanged instead of adding a chunking system.
class MyMemoryTranslation {
  static const int _maxSourceBytes = 500;

  static final ValueNotifier<int> _notifier = ValueNotifier<int>(0);
  static final Map<String, String> _translations = <String, String>{};
  static final Set<String> _requested = <String>{};
  static http.Client _client = http.Client();

  /// Notifies listeners when a translation becomes available.
  static ValueNotifier<int> get notifier => _notifier;

  /// Returns the translation for [targetLocale], or [source] while it is pending.
  ///
  /// English and Romanian are detected with a small heuristic so Romanian text
  /// can also be shown in English without changing the saved value.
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

  static String _detectLocale(String text) {
    if (RegExp(r'[ăâîșțĂÂÎȘȚ]').hasMatch(text)) return 'ro';
    final romanianWords = RegExp(
      r'\b(si|și|reteta|rețetă|ingrediente|preparare|unt|lapte|oua|ouă|pentru)\b',
      caseSensitive: false,
    );
    return romanianWords.hasMatch(text) ? 'ro' : 'en';
  }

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
      // The original source remains visible when the request fails.
    }
  }

  /// Overrides the HTTP client, primarily for tests.
  static void setClientForTesting(http.Client? client) {
    _client = client ?? http.Client();
  }

  /// Clears session translations and request state, primarily for tests.
  static void resetForTesting() {
    _translations.clear();
    _requested.clear();
    _notifier.value = 0;
    _client.close();
    _client = http.Client();
  }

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
