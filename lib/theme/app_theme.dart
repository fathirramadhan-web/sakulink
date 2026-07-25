import 'package:material_ui/material_ui.dart';

class SakuPalette {
  final Color bg;
  final Color bgElevated;
  final Color card;
  final Color cardSoft;
  final Color primary;
  final Color primarySoft;
  final Color sage;
  final Color sageSoft;
  final Color amber;
  final Color ink;
  final Color muted;
  final Color border;
  final Color danger;
  final Color navSurface;
  final bool isDark;

  const SakuPalette({
    required this.bg,
    required this.bgElevated,
    required this.card,
    required this.cardSoft,
    required this.primary,
    required this.primarySoft,
    required this.sage,
    required this.sageSoft,
    required this.amber,
    required this.ink,
    required this.muted,
    required this.border,
    required this.danger,
    required this.navSurface,
    required this.isDark,
  });

  static const light = SakuPalette(
    bg: Color(0xFFFAF5EE),
    bgElevated: Color(0xFFFFFFFF),
    card: Color(0xFFF3ECE2),
    cardSoft: Color(0xFFEAE1D5),
    primary: Color(0xFFC96846),
    primarySoft: Color(0xFFF5DFD6),
    sage: Color(0xFF5E7A66),
    sageSoft: Color(0xFFE2ECE4),
    amber: Color(0xFFD89A48),
    ink: Color(0xFF25201C),
    muted: Color(0xFF746A62),
    border: Color(0xFFE1D6C9),
    danger: Color(0xFFB84A39),
    navSurface: Color(0xFFFBF8F3),
    isDark: false,
  );

  static const dark = SakuPalette(
    bg: Color(0xFF17191B),
    bgElevated: Color(0xFF222528),
    card: Color(0xFF292D30),
    cardSoft: Color(0xFF33373B),
    primary: Color(0xFFE0825E),
    primarySoft: Color(0xFF3E2921),
    sage: Color(0xFF88AA91),
    sageSoft: Color(0xFF243128),
    amber: Color(0xFFEAB364),
    ink: Color(0xFFF3EDE4),
    muted: Color(0xFFA89F96),
    border: Color(0xFF3A3E42),
    danger: Color(0xFFE26D5A),
    navSurface: Color(0xFF212427),
    isDark: true,
  );

  static SakuPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

class SakuTheme {
  static ThemeData build(SakuPalette palette) {
    final brightness = palette.isDark ? Brightness.dark : Brightness.light;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.primary,
      onPrimary: Colors.white,
      secondary: palette.sage,
      onSecondary: Colors.white,
      error: palette.danger,
      onError: Colors.white,
      surface: palette.bgElevated,
      onSurface: palette.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.bg,
      canvasColor: palette.bg,
      dividerColor: palette.border,
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontFamily: 'serif',
          fontSize: 30,
          fontWeight: FontWeight.w500,
          color: palette.ink,
          letterSpacing: -0.4,
        ),
        headlineSmall: TextStyle(
          fontFamily: 'serif',
          fontSize: 24,
          fontWeight: FontWeight.w500,
          color: palette.ink,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontFamily: 'serif',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: palette.ink,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: palette.ink,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          color: palette.ink,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: palette.muted,
          height: 1.4,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.4,
          color: palette.muted,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.bgElevated,
        contentTextStyle: TextStyle(color: palette.ink),
      ),
    );
  }

  static TextStyle serif(BuildContext context,
      {double size = 26, FontWeight weight = FontWeight.w500, Color? color}) {
    final p = SakuPalette.of(context);
    return TextStyle(
      fontFamily: 'serif',
      fontSize: size,
      fontWeight: weight,
      color: color ?? p.ink,
      letterSpacing: -0.3,
      height: 1.15,
    );
  }
}
