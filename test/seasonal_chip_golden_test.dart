// Visualization capture, not a behavioral test: renders the Start Page's
// seasonal chip using the real GameTheme.seasonalAccentFor(month) for all
// four seasons and writes PNGs to build/seasonal_previews/.
//
// Run with: flutter test test/seasonal_chip_golden_test.dart
// The chip widget below is copied verbatim from the Container in
// lib/screens/start_page.dart (the PressableScale/StaggeredEntrance wrappers
// are omitted because they only affect interaction and entrance animation).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_application_cooklogic/theme/game_theme.dart';

const _chipKey = Key('seasonal-chip');

Future<void> _loadFonts() async {
  final root =
      Platform.environment['FLUTTER_ROOT'] ?? 'C:/flutter';
  final dir = '$root/bin/cache/artifacts/material_fonts/';
  await _loadFamily('Roboto', [
    '${dir}roboto-regular.ttf',
    '${dir}roboto-bold.ttf',
  ]);
  await _loadFamily('MaterialIcons', [
    '${dir}materialicons-regular.otf',
  ]);
}

Future<void> _loadFamily(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final path in files) {
    final bytes = await File(path).readAsBytes();
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
  }
  await loader.load();
}

Widget _buildChip(SeasonalAccent accent) {
  return Container(
    key: _chipKey,
    padding: const EdgeInsets.symmetric(
      horizontal: 14,
      vertical: 6,
    ),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: accent.color.withValues(alpha: 0.5),
      ),
      boxShadow: [
        BoxShadow(
          color: accent.color.withValues(alpha: 0.2),
          blurRadius: 4,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          accent.icon,
          size: 16,
          color: accent.color,
        ),
        const SizedBox(width: 6),
        Text(
          accent.label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: 'Roboto',
            color: Colors.grey.shade700,
          ),
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('captures the seasonal chip in all four seasons', (tester) async {
    const monthsBySeason = {
      'spring': ['4', 'MARCH - MAY'],
      'summer': ['7', 'JUNE - AUGUST'],
      'autumn': ['10', 'SEPTEMBER - NOVEMBER'],
      'winter': ['1', 'DECEMBER - FEBRUARY'],
    };

    final outDir = Directory('build/seasonal_previews');
    outDir.createSync(recursive: true);

    for (final entry in monthsBySeason.entries) {
      final accent = GameTheme.seasonalAccentFor(int.parse(entry.value[0]));

      await tester.binding.setSurfaceSize(const Size(360, 140));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: ColoredBox(
            color: const Color(0xFFFFF8E1),
            child: RepaintBoundary(
              key: const Key('capture'),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    entry.value[1],
                    style: const TextStyle(
                      fontSize: 11,
                      letterSpacing: 1,
                      fontFamily: 'Roboto',
                      color: Color(0xFF9E9E9E),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildChip(accent!),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const Key('capture')),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 3.0);
        final byteData =
            await image.toByteData(format: ImageByteFormat.png);
        final file =
            File('build/seasonal_previews/${entry.key}.png');
        file.writeAsBytesSync(byteData!.buffer.asUint8List());
        image.dispose();
      });
    }
  });
}
