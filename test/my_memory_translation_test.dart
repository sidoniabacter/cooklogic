import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_application_cooklogic/utils/my_memory_translation.dart';

void main() {
  setUp(() {
    MyMemoryTranslation.resetForTesting();
  });

  tearDown(() {
    MyMemoryTranslation.resetForTesting();
  });

  test('translates English to Romanian once and notifies', () async {
    var requests = 0;
    MyMemoryTranslation.setClientForTesting(
      MockClient((request) async {
        requests++;
        expect(request.url.queryParameters['langpair'], 'en|ro');
        expect(request.url.queryParameters['q'], 'Hello');
        return http.Response.bytes(
          utf8.encode(
            jsonEncode(<String, Object?>{
              'responseStatus': 200,
              'responseData': <String, Object?>{
                'translatedText': 'Bună ziua',
              },
            }),
          ),
          200,
        );
      }),
    );

    expect(MyMemoryTranslation.translate('Hello', 'ro'), 'Hello');
    expect(MyMemoryTranslation.translate('Hello', 'ro'), 'Hello');
    await waitUntil(() => MyMemoryTranslation.notifier.value == 1);

    expect(MyMemoryTranslation.translate('Hello', 'ro'), 'Bună ziua');
    expect(requests, 1);
  });

  test('translates Romanian to English and decodes entities', () async {
    MyMemoryTranslation.setClientForTesting(
      MockClient((request) async {
        expect(request.url.queryParameters['langpair'], 'ro|en');
        expect(request.url.queryParameters['q'], 'Bună ziua');
        return http.Response.bytes(
          utf8.encode(
            jsonEncode(<String, Object?>{
              'responseStatus': 200,
              'responseData': <String, Object?>{
                'translatedText': 'Good &amp; welcome',
              },
            }),
          ),
          200,
        );
      }),
    );

    expect(MyMemoryTranslation.translate('Bună ziua', 'en'), 'Bună ziua');
    await waitUntil(() => MyMemoryTranslation.notifier.value == 1);
    expect(MyMemoryTranslation.translate('Bună ziua', 'en'), 'Good & welcome');
  });

  test('does not request text already in the selected language', () async {
    var requests = 0;
    MyMemoryTranslation.setClientForTesting(
      MockClient((request) async {
        requests++;
        return http.Response('{}', 200);
      }),
    );

    expect(MyMemoryTranslation.translate('Hello', 'en'), 'Hello');
    expect(MyMemoryTranslation.translate('Bună ziua', 'ro'), 'Bună ziua');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(requests, 0);
  });

  test('keeps original text after failure without retrying', () async {
    var requests = 0;
    MyMemoryTranslation.setClientForTesting(
      MockClient((request) async {
        requests++;
        return http.Response('error', 500);
      }),
    );

    expect(MyMemoryTranslation.translate('Hello', 'ro'), 'Hello');
    await waitUntil(() => requests == 1);
    await Future<void>.delayed(const Duration(milliseconds: 50));

    expect(MyMemoryTranslation.translate('Hello', 'ro'), 'Hello');
    expect(requests, 1);
    expect(MyMemoryTranslation.notifier.value, 0);
  });

  test('leaves long text unchanged instead of chunking', () async {
    var requests = 0;
    MyMemoryTranslation.setClientForTesting(
      MockClient((request) async {
        requests++;
        return http.Response('{}', 200);
      }),
    );
    final source = List<String>.filled(200, 'word').join(' ');

    expect(MyMemoryTranslation.translate(source, 'ro'), source);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(requests, 0);
  });
}

/// Așteaptă până când [condition] devine adevărată (cu timeout).
Future<void> waitUntil(bool Function() condition) async {
  for (var attempt = 0; attempt < 200; attempt++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  throw StateError('Translation condition was not met within timeout');
}
