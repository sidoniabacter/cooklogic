import 'package:material_ui/material_ui.dart';

/// Game theme configuration for CookLogic
///
/// This creates a fun, game-like appearance for the recipe app
class GameTheme {
  /// Primary color scheme for the game
  static const ColorScheme colorScheme = ColorScheme(
    primary: Color(0xFFFF6B35), // Vibrant orange
    primaryContainer: Color(0xFFFFE0B2), // Light orange
    secondary: Color(0xFFFFA726), // Amber
    secondaryContainer: Color(0xFFFFD54F), // Golden yellow
    surface: Color(0xFFF5F5F5), // Warm cream background
    error: Color(0xFFD32F2F), // Error red
    onPrimary: Colors.white,
    onSecondary: Colors.black,
    onSurface: Colors.black87,
    onError: Colors.white,
    brightness: Brightness.light,
  );

  /// Main theme data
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
        shadowColor: const Color(0xFFFFCC80),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        titleTextStyle: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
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
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.primary, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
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
          borderSide: BorderSide(color: GameTheme.orange200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: GameTheme.orange200, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: GameTheme.orange400, width: 3),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.secondaryContainer,
        labelStyle: const TextStyle(color: Colors.black87),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: colorScheme.primary,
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

  /// Gradient for game header
  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFFFF6B35), Color(0xFFFFA726)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Gradient for buttons
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [Color(0xFFFF6B35), Color(0xFFFF8A65)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Color for experience points
  static const Color xpColor = Color(0xFF4CAF50);

  /// Color for coins
  static const Color coinColor = Color(0xFFFFD700);

  /// Color for stars
  static const Color starColor = Color(0xFFFFEB3B);

  // Tier 1 (Sunset Orange) palette values, usable in const expressions.
  // These mirror the Material colors the screens used before centralization,
  // so the app looks exactly as before.

  /// Brand primary, same as [colorScheme]'s primary
  static const Color primaryColor = Color(0xFFFF6B35);

  /// Brand secondary, same as [colorScheme]'s secondary
  static const Color secondaryColor = Color(0xFFFFA726);

  /// Decorative red for highlights (badges, stat icons)
  static const Color accentColor = Color(0xFFF44336);

  /// Mid orange (the classic Material orange the screens used directly)
  static const Color orange500 = Color(0xFFFF9800);

  /// Bright yellow (the classic Material yellow the screens used directly)
  static const Color yellow500 = Color(0xFFFFEB3B);

  /// Deep orange (the classic Material deep orange the screens used directly)
  static const Color deepOrange500 = Color(0xFFFF5722);

  /// Orange tints, matching Material orange shades
  static const Color orange50 = Color(0xFFFFF3E0);
  static const Color orange100 = Color(0xFFFFE0B2);
  static const Color orange200 = Color(0xFFFFCC80);
  static const Color orange300 = Color(0xFFFFB74D);
  static const Color orange400 = Color(0xFFFFA726);
  static const Color orange700 = Color(0xFFF57C00);
  static const Color orange800 = Color(0xFFEF6C00);

  /// Light lemon tint used in card gradients
  static const Color tintLemon = Color(0xFFFFF081);

  /// Page background gradient, top and bottom
  static const Color bgTop = Color(0xFFFFF8E1);
  static const Color bgBottom = Color(0xFFFFECB3);
}
