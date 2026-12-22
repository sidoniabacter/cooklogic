import 'package:material_ui/material_ui.dart';

/// Configurația temei de joc pentru CookLogic
///
/// Creează o aparență distractivă, asemănătoare unui joc, pentru aplicația de rețete.
/// Paleta se schimbă odată cu nivelul jucătorului (culorile rangurilor de bucătărie,
/// vezi docs/PRODUCT.md): treapta 1 păstrează aspectul original Sunset Orange.
class GameTheme {
  /// Paleta rangului activ. Sincronizată cu nivelul jucătorului prin [syncLevel];
  /// implicit este treapta 1, pentru ca o aplicație proaspăt instalată să arate exact ca înainte.
  static RankPalette active = rankPalettes.first;

  /// Paleta pentru rangul atins de [level].
  static RankPalette paletteFor(int level) {
    if (level >= 30) return rankPalettes[4];
    if (level >= 20) return rankPalettes[3];
    if (level >= 10) return rankPalettes[2];
    if (level >= 5) return rankPalettes[1];
    return rankPalettes[0];
  }

  /// Setează GameTheme pe paleta corespunzătoare nivelului [level].
  static void syncLevel(int level) {
    active = paletteFor(level);
  }

  /// Cele cinci palete de ranguri de bucătărie, în ordinea nivelurilor.
  static const List<RankPalette> rankPalettes = [
    RankPalette(
      name: 'Sunset Orange',
      primary: Color(0xFFFF6B35),
      secondary: Color(0xFFFFA726),
      mid: Color(0xFFFF9800),
      bright: Color(0xFFFFEB3B),
      deep: Color(0xFFFF5722),
      accent: Color(0xFFFFD54F),
      onPrimary: Color(0xFFFFFFFF),
      tint50: Color(0xFFFFF3E0),
      tint100: Color(0xFFFFE0B2),
      tint200: Color(0xFFFFCC80),
      tint300: Color(0xFFFFB74D),
      tint400: Color(0xFFFFA726),
      deep700: Color(0xFFF57C00),
      deep800: Color(0xFFEF6C00),
      lemon: Color(0xFFFFF081),
      bgTop: Color(0xFFFFF8E1),
      bgBottom: Color(0xFFFFECB3),
    ),
    RankPalette(
      name: 'Basil & Herb',
      primary: Color(0xFF66BB6A),
      secondary: Color(0xFFA5D6A7),
      mid: Color(0xFF4CAF50),
      bright: Color(0xFFFFEB3B),
      deep: Color(0xFF43A047),
      accent: Color(0xFFE53935),
      onPrimary: Color(0xFFFFFFFF),
      tint50: Color(0xFFE8F5E9),
      tint100: Color(0xFFC8E6C9),
      tint200: Color(0xFFA5D6A7),
      tint300: Color(0xFF81C784),
      tint400: Color(0xFF66BB6A),
      deep700: Color(0xFF388E3C),
      deep800: Color(0xFF2E7D32),
      lemon: Color(0xFFDCEDC8),
      bgTop: Color(0xFFF2FBF3),
      bgBottom: Color(0xFFD9F0DC),
    ),
    RankPalette(
      name: 'Tomato Harvest',
      primary: Color(0xFFE53935),
      secondary: Color(0xFFEF9A9A),
      mid: Color(0xFFEF5350),
      bright: Color(0xFFFFEB3B),
      deep: Color(0xFFD32F2F),
      accent: Color(0xFF66BB6A),
      onPrimary: Color(0xFFFFFFFF),
      tint50: Color(0xFFFFEBEE),
      tint100: Color(0xFFFFCDD2),
      tint200: Color(0xFFEF9A9A),
      tint300: Color(0xFFE57373),
      tint400: Color(0xFFEF5350),
      deep700: Color(0xFFD32F2F),
      deep800: Color(0xFFC62828),
      lemon: Color(0xFFFFCDD2),
      bgTop: Color(0xFFFFF3F2),
      bgBottom: Color(0xFFFFDBD8),
    ),
    RankPalette(
      name: 'Ceramic Tile',
      primary: Color(0xFF4FC3F7),
      secondary: Color(0xFF9EDCF9),
      mid: Color(0xFF29B6F6),
      bright: Color(0xFFFFEB3B),
      deep: Color(0xFF039BE5),
      accent: Color(0xFFE53935),
      onPrimary: Color(0xFFFFFFFF),
      tint50: Color(0xFFE1F5FE),
      tint100: Color(0xFFB3E5FC),
      tint200: Color(0xFF81D4FA),
      tint300: Color(0xFF4FC3F7),
      tint400: Color(0xFF29B6F6),
      deep700: Color(0xFF0288D1),
      deep800: Color(0xFF0277BD),
      lemon: Color(0xFFB3E5FC),
      bgTop: Color(0xFFF0FAFE),
      bgBottom: Color(0xFFD6F0FA),
    ),
    RankPalette(
      name: 'Saffron Gold',
      primary: Color(0xFFEFB000),
      secondary: Color(0xFFF5C542),
      mid: Color(0xFFE8A700),
      bright: Color(0xFFF5C542),
      deep: Color(0xFFD19400),
      accent: Color(0xFFE53935),
      onPrimary: Color(0xFF4E342E),
      tint50: Color(0xFFFFF8E1),
      tint100: Color(0xFFFFECB3),
      tint200: Color(0xFFFFE082),
      tint300: Color(0xFFFFD54F),
      tint400: Color(0xFFFFCA28),
      deep700: Color(0xFFB98A00),
      deep800: Color(0xFF8F6A00),
      lemon: Color(0xFFFFF0BF),
      bgTop: Color(0xFFFFFDF2),
      bgBottom: Color(0xFFFFF0BF),
    ),
  ];

  /// Culoarea primară a brandului pentru rangul activ, identică cu primary din [colorScheme]
  static Color get primaryColor => active.primary;

  /// Culoarea secundară a brandului pentru rangul activ
  static Color get secondaryColor => active.secondary;

  /// Roșu decorativ pentru evidenieri (insigne, icoane de statistici)
  static Color get accentColor => active.accent;

  /// Tonul mediu al brandului (portocaliul Material clasic folosit direct de ecrane)
  static Color get orange500 => active.mid;

  /// Ton luminos de evidențiere (rolul galben Material clasic)
  static Color get yellow500 => active.bright;

  /// Ton închis al brandului (rolul portocaliu închis clasic)
  static Color get deepOrange500 => active.deep;

  /// Nuanțe deschise ale rangului activ, pentru carduri, chenare și umpleri moi
  static Color get orange50 => active.tint50;
  static Color get orange100 => active.tint100;
  static Color get orange200 => active.tint200;
  static Color get orange300 => active.tint300;
  static Color get orange400 => active.tint400;
  static Color get orange700 => active.deep700;
  static Color get orange800 => active.deep800;

  /// Nuanță deschisă de lămâie, folosită în gradienturile cardurilor
  static Color get tintLemon => active.lemon;

  /// Gradientul de fundal al paginii, partea de sus și de jos
  static Color get bgTop => active.bgTop;
  static Color get bgBottom => active.bgBottom;

  /// Schema de culori primară pentru joc
  static ColorScheme get colorScheme => ColorScheme(
    primary: active.primary,
    primaryContainer: active.tint100,
    secondary: active.secondary,
    secondaryContainer: active.tint200,
    surface: active.bgTop,
    error: const Color(0xFFD32F2F), // Roșu de eroare
    onPrimary: active.onPrimary,
    onSecondary: Colors.black,
    onSurface: Colors.black87,
    onError: Colors.white,
    brightness: Brightness.light,
  );

  /// Datele principale ale temei, construite din paleta rangului activ
  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      // Tranziții de pagină glisând în sus, uniforme pe toate platformele,
      // în locul tranziției implicite de zoom
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 8,
        shadowColor: active.tint200,
        backgroundColor: active.primary,
        foregroundColor: active.onPrimary,
        titleTextStyle: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: active.primary,
          foregroundColor: active.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: active.primary,
          side: BorderSide(color: active.primary, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: active.primary,
        foregroundColor: active.onPrimary,
        extendedPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: active.tint200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: active.tint200, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: active.tint400, width: 3),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: active.tint200,
        labelStyle: const TextStyle(color: Colors.black87),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: active.primary,
        unselectedItemColor: Colors.grey.shade500,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [
            Shadow(color: Colors.black26, offset: Offset(2, 2), blurRadius: 4),
          ],
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: Colors.black87),
        bodyMedium: TextStyle(fontSize: 14, color: Colors.black87),
      ),
    );
  }

  /// Gradient pentru antetul jocului
  static LinearGradient get headerGradient => LinearGradient(
    colors: [active.primary, active.secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient pentru butoane
  static LinearGradient get buttonGradient => LinearGradient(
    colors: [active.primary, active.mid],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Culoare pentru punctele de experiență
  static const Color xpColor = Color(0xFF4CAF50);

  /// Culoare pentru monede
  static const Color coinColor = Color(0xFFFFD700);

  /// Culoare pentru stele
  static const Color starColor = Color(0xFFFFEB3B);

  /// Accentul decorativ al sezonului curent, după luna calendaristică.
  ///
  /// Doar decorație (chipul de pe pagina de start): nu atinge paletele de
  /// rank și nici culorile semantice.
  static SeasonalAccent? get seasonalAccent =>
      seasonalAccentFor(DateTime.now().month);

  /// Accentul sezonier pentru o lună anume (1-12): primăvară, vară, toamnă
  /// sau iarnă.
  static SeasonalAccent? seasonalAccentFor(int month) {
    switch (month) {
      case 3:
      case 4:
      case 5:
        return const SeasonalAccent(
          key: 'spring',
          icon: Icons.local_florist,
          color: Color(0xFF66BB6A),
          label: 'Fresh Spring',
        );
      case 6:
      case 7:
      case 8:
        return const SeasonalAccent(
          key: 'summer',
          icon: Icons.wb_sunny,
          color: Color(0xFFFB8C00),
          label: 'Summer Harvest',
        );
      case 9:
      case 10:
      case 11:
        return const SeasonalAccent(
          key: 'autumn',
          icon: Icons.forest,
          color: Color(0xFF8D6E63),
          label: 'Autumn Harvest',
        );
      case 12:
      case 1:
      case 2:
        return const SeasonalAccent(
          key: 'winter',
          icon: Icons.ac_unit,
          color: Color(0xFF4FC3F7),
          label: 'Cozy Winter',
        );
      default:
        return null;
    }
  }

  /// Culorile skinurilor de frigider cumpărabile, centralizate aici ca
  /// orice culoare decorativă: [accent, fundalMoale]. Skinul clasic nu
  /// figurează — frigiderul cade pe paletele GameTheme obișnuite.
  static const Map<String, List<Color>> fridgeSkinColors = {
    'skin_mint': [Color(0xFF66BB6A), Color(0xFFE8F5E9)],
    'skin_sky': [Color(0xFF4FC3F7), Color(0xFFE1F5FE)],
    'skin_sunset': [Color(0xFFFF6B35), Color(0xFFFFF8E1)],
    'skin_tomato': [Color(0xFFE53935), Color(0xFFFFF3F2)],
    'skin_gold': [Color(0xFFEFB000), Color(0xFFFFFDF2)],
  };

  /// Culorile skinului de frigider cu [id], sau null pentru cel clasic
  static List<Color>? fridgeSkinFor(String id) => fridgeSkinColors[id];
}

/// Accentul decorativ sezonier: cheia sezonului, icoană, culoare fixă și
/// etichetă scurtă.
class SeasonalAccent {
  /// Cheia sezonului ('spring', 'summer', 'autumn', 'winter')
  final String key;
  final IconData icon;
  final Color color;
  final String label;

  const SeasonalAccent({
    required this.key,
    required this.icon,
    required this.color,
    required this.label,
  });
}

/// O paletă de rang de bucătărie: toate culorile care se schimbă cu nivelul.
///
/// Numele câmpurilor descriu rolul în interfață, nu nuanța: [mid] este
/// tonul Material-500 clasic pe care ecranele îl foloseau pentru icoane și chip-uri,
/// [bright] partenerul luminos din gradient, [deep] tonul mai închis de evidențiere,
/// iar scara de nuanțe oglindește vechile nuanțe de portocaliu Material.
class RankPalette {
  final String name;
  final Color primary;
  final Color secondary;
  final Color mid;
  final Color bright;
  final Color deep;
  final Color accent;
  final Color onPrimary;
  final Color tint50;
  final Color tint100;
  final Color tint200;
  final Color tint300;
  final Color tint400;
  final Color deep700;
  final Color deep800;
  final Color lemon;
  final Color bgTop;
  final Color bgBottom;

  const RankPalette({
    required this.name,
    required this.primary,
    required this.secondary,
    required this.mid,
    required this.bright,
    required this.deep,
    required this.accent,
    required this.onPrimary,
    required this.tint50,
    required this.tint100,
    required this.tint200,
    required this.tint300,
    required this.tint400,
    required this.deep700,
    required this.deep800,
    required this.lemon,
    required this.bgTop,
    required this.bgBottom,
  });
}
