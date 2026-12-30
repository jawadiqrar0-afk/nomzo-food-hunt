import 'package:material_ui/material_ui.dart';

class NomzoColors {
  static const Color bgDeep = Color(0xFF140829);
  static const Color bgPrimary = Color(0xFF1E0E38);
  static const Color bgCard = Color(0xFF2B1450);
  static const Color bgCardLight = Color(0xFF3A1D69);
  static const Color borderPurple = Color(0xFF5D34A1);

  static const Color orange = Color(0xFFFF7A00);
  static const Color orangeLight = Color(0xFFFFA524);
  static const Color orangeDark = Color(0xFFC44D00);

  static const Color yellow = Color(0xFFFFD500);
  static const Color yellowLight = Color(0xFFFFEB70);
  static const Color yellowDark = Color(0xFFC78F00);

  static const Color emerald = Color(0xFF2CE69B);
  static const Color emeraldDark = Color(0xFF109662);

  static const Color cyan = Color(0xFF3EC9FF);
  static const Color cyanDark = Color(0xFF0E7DC2);

  static const Color pink = Color(0xFFFF4D8D);
  static const Color red = Color(0xFFFF4757);
  static const Color redDark = Color(0xFFB51E2E);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFD6C8F2);
  static const Color textMuted = Color(0xFFA08DC4);
}

class NomzoTheme {
  static ThemeData buildTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: NomzoColors.bgPrimary,
      colorScheme: const ColorScheme.dark(
        primary: NomzoColors.orange,
        secondary: NomzoColors.yellow,
        surface: NomzoColors.bgCard,
        error: NomzoColors.red,
        onPrimary: Color(0xFF1E0E38),
        onSecondary: Color(0xFF1E0E38),
        onSurface: NomzoColors.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: NomzoColors.textPrimary,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.6,
          color: NomzoColors.textPrimary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: NomzoColors.bgCardLight,
        contentTextStyle: const TextStyle(
          color: NomzoColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: NomzoColors.yellow, width: 1.5),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: NomzoColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: NomzoColors.borderPurple, width: 2),
        ),
      ),
    );
  }
}
