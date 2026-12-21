// Captură de vizualizare, nu un test behavioral: randează widget-ul
// StreakCalendar din lib/widgets/streak_calendar.dart în trei stări realiste
// și scrie PNG-uri în build/seasonal_previews/.
//
// Rulează cu: flutter test test/streak_calendar_capture_test.dart
// Starea este condusă prin API-ul public real (GameState.reset și
// recordDailyActivity), exact ca în rank_badge_streak_test.dart.
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_application_cooklogic/utils/game_state.dart';
import 'package:flutter_application_cooklogic/widgets/streak_calendar.dart';

const _captureKey = Key('capture');

/// Încarcă fonturile Roboto și MaterialIcons din cache-ul artifactelor Flutter.
Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'] ?? 'C:/flutter';
  final dir = '$root/bin/cache/artifacts/material_fonts/';
  await _loadFamily('Roboto', [
    '${dir}roboto-regular.ttf',
    '${dir}roboto-bold.ttf',
  ]);
  await _loadFamily('MaterialIcons', [
    '${dir}materialicons-regular.otf',
  ]);
}

/// Încarcă familia de font [family] din fișierele [files].
Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    final bytes = await File(path).readAsBytes();
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
  }
  await loader.load();
}

/// Randează calendarul și scrie captura PNG în fișierul [fileName].
Future<void> _capture(WidgetTester tester, String fileName) async {
  Directory('build/seasonal_previews').createSync(recursive: true);
  await tester.binding.setSurfaceSize(const Size(360, 360));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'Roboto'),
      home: ColoredBox(
        color: const Color(0xFFFFF8E1),
        child: RepaintBoundary(
          key: _captureKey,
          child: DefaultTextStyle.merge(
            style: const TextStyle(fontFamily: 'Roboto'),
            child: Padding(
              padding: EdgeInsets.all(24),
              child: StreakCalendar(),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();

  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_captureKey),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final byteData = await image.toByteData(format: ImageByteFormat.png);
    File('build/seasonal_previews/$fileName')
        .writeAsBytesSync(byteData!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  setUpAll(_loadFonts);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GameState.reset();
  });

  testWidgets('captures an active streak month', (tester) async {
    final today = DateTime.now();
    // Un sir de 7 zile la inceputul lunii (recordul), apauza, apoi 5 zile
    // consecutive pana azi (streakul curent).
    for (var i = 2; i <= 8; i++) {
      GameState.recordDailyActivity(today: DateTime(today.year, today.month, i));
    }
    for (var i = 4; i >= 0; i--) {
      GameState.recordDailyActivity(
        today: today.subtract(Duration(days: i)),
      );
    }
    await _capture(tester, 'streak_active.png');
  });

  testWidgets('captures an empty first-use month', (tester) async {
    await _capture(tester, 'streak_empty.png');
  });

  testWidgets('captures a month where today was not opened yet', (tester) async {
    final today = DateTime.now();
    for (var i = 3; i >= 1; i--) {
      GameState.recordDailyActivity(
        today: today.subtract(Duration(days: i)),
      );
    }
    await _capture(tester, 'streak_missed_today.png');
  });
}
