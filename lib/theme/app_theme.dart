// lib/theme/app_theme.dart
// Charte graphique centralisee de Neuro Vision Nine.
// Contient le theme clair (light) et le theme sombre (dark).
// Ne jamais ecrire de couleur en dur dans les ecrans.

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Palette de couleurs - Theme clair
// - primary: #0D47A1 (bleu fonce)
// - primaryLight: #1976D2 (bleu moyen)
// - darkNavy: #1A237E
// - secondary: #00ACC1 (cyan)
// - accent: #FF6F00 (orange)
// - background: #F5F7FA (gris tres clair)
// - surface: #FFFFFF
// - success: #2E7D32 (vert)
// - warning: #F57F17 (jaune)
// - error: #C62828 (rouge)
// - textPrimary: #424242
// - textMuted: #9E9E9E

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0D47A1);
  static const Color primaryLight = Color(0xFF1976D2);
  static const Color darkNavy = Color(0xFF1A237E);
  static const Color secondary = Color(0xFF00ACC1);
  static const Color secondaryDark = Color(0xFF006064);
  static const Color accent = Color(0xFFFF6F00);
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF57F17);
  static const Color error = Color(0xFFC62828);
  static const Color textPrimary = Color(0xFF424242);
  static const Color textMuted = Color(0xFF9E9E9E);

  static Color confidenceColor(double score) {
    if (score >= 0.70) return success;
    if (score >= 0.50) return warning;
    return error;
  }
}

// Palette de couleurs - Theme sombre

class AppColorsDark {
  AppColorsDark._();

  // Fond principal bleu nuit profond
  static const Color background = Color(0xFF0A0E1A);

  // Surface des cards et modals
  static const Color surface = Color(0xFF111827);

  // Surface secondaire (cards imbriquees)
  static const Color surfaceVariant = Color(0xFF1C2333);

  // Bleu principal adapte au fond sombre
  static const Color primary = Color(0xFF1976D2);
  static const Color primaryLight = Color(0xFF42A5F5);

  // Cyan electrique - plus vif sur fond sombre
  static const Color secondary = Color(0xFF00E5FF);
  static const Color secondaryDark = Color(0xFF00ACC1);

  // Orange chaud pour les actions
  static const Color accent = Color(0xFFFF8F00);

  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFFB300);
  static const Color error = Color(0xFFEF5350);

  // Texte blanc casse bleuté
  static const Color textPrimary = Color(0xFFE8EAF6);
  static const Color textMuted = Color(0xFF546E7A);

  // Bordures subtiles
  static const Color border = Color(0xFF1E2A3A);

  static Color confidenceColor(double score) {
    if (score >= 0.70) return success;
    if (score >= 0.50) return warning;
    return error;
  }
}

// Gradients reutilisables

class AppGradients {
  AppGradients._();

  static const LinearGradient splash = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.primary, AppColors.darkNavy],
  );

  static const LinearGradient cnnCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primary, AppColors.primaryLight],
  );

  static const LinearGradient lstmCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.secondaryDark, AppColors.secondary],
  );

  static const LinearGradient weather = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primary, AppColors.secondary],
  );

  // Gradients theme sombre
  static const LinearGradient splashDark = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0D47A1), Color(0xFF0A0E1A)],
  );

  static const LinearGradient cnnCardDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
  );

  static const LinearGradient lstmCardDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00838F), Color(0xFF00E5FF)],
  );

  static const LinearGradient weatherDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1565C0), Color(0xFF00838F)],
  );

  // Retourne le bon gradient selon le theme
  static LinearGradient getSplash(bool isDark) => isDark ? splashDark : splash;
  static LinearGradient getCnnCard(bool isDark) =>
      isDark ? cnnCardDark : cnnCard;
  static LinearGradient getLstmCard(bool isDark) =>
      isDark ? lstmCardDark : lstmCard;
  static LinearGradient getWeather(bool isDark) =>
      isDark ? weatherDark : weather;
}

// Styles de texte partages (indépendants du theme)

class AppTextStyles {
  AppTextStyles._();

  static TextStyle numericLarge(Color color) => GoogleFonts.robotoMono(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle numericSmall(Color color) => GoogleFonts.robotoMono(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: color,
      );
}

// Theme Flutter principal - clair

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        error: AppColors.error,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _buildTextTheme(AppColors.textPrimary, AppColors.textMuted),
      appBarTheme: _buildAppBarTheme(AppColors.primary),
      elevatedButtonTheme: _buildElevatedButtonTheme(AppColors.primary),
      outlinedButtonTheme: _buildOutlinedButtonTheme(AppColors.primary),
      cardTheme: _buildCardTheme(AppColors.surface),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 8,
        shape: CircleBorder(),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.surface,
      ),
      inputDecorationTheme:
          _buildInputTheme(AppColors.primary, AppColors.textMuted),
      dividerTheme: const DividerThemeData(
        color: AppColors.background,
        thickness: 1,
      ),
    );
  }

  // Theme sombre

  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColorsDark.primary,
        brightness: Brightness.dark,
        primary: AppColorsDark.primary,
        secondary: AppColorsDark.secondary,
        error: AppColorsDark.error,
        surface: AppColorsDark.surface,
      ),
      scaffoldBackgroundColor: AppColorsDark.background,
      textTheme:
          _buildTextTheme(AppColorsDark.textPrimary, AppColorsDark.textMuted),
      appBarTheme: _buildAppBarTheme(AppColorsDark.surface),
      elevatedButtonTheme: _buildElevatedButtonTheme(AppColorsDark.primary),
      outlinedButtonTheme: _buildOutlinedButtonTheme(AppColorsDark.primary),
      cardTheme: _buildCardTheme(AppColorsDark.surface),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColorsDark.accent,
        foregroundColor: Colors.white,
        elevation: 8,
        shape: CircleBorder(),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColorsDark.surface,
        selectedItemColor: AppColorsDark.secondary,
        unselectedItemColor: AppColorsDark.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColorsDark.surfaceVariant,
      ),
      inputDecorationTheme:
          _buildInputTheme(AppColorsDark.primary, AppColorsDark.textMuted),
      dividerTheme: const DividerThemeData(
        color: AppColorsDark.border,
        thickness: 1,
      ),
    );
  }

  // Builders partages entre les deux themes

  static TextTheme _buildTextTheme(Color primary, Color muted) {
    return GoogleFonts.poppinsTextTheme().copyWith(
      displayLarge: GoogleFonts.poppins(
          fontSize: 26, fontWeight: FontWeight.w600, color: primary),
      displayMedium: GoogleFonts.poppins(
          fontSize: 20, fontWeight: FontWeight.w600, color: primary),
      displaySmall: GoogleFonts.poppins(
          fontSize: 16, fontWeight: FontWeight.w500, color: primary),
      bodyLarge: GoogleFonts.poppins(
          fontSize: 14, fontWeight: FontWeight.w400, color: primary),
      bodySmall: GoogleFonts.poppins(
          fontSize: 12, fontWeight: FontWeight.w400, color: muted),
      labelSmall:
          GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500),
    );
  }

  static AppBarTheme _buildAppBarTheme(Color bgColor) {
    return AppBarTheme(
      backgroundColor: bgColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: GoogleFonts.poppins(
          fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
    );
  }

  static ElevatedButtonThemeData _buildElevatedButtonTheme(Color color) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle:
            GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  static OutlinedButtonThemeData _buildOutlinedButtonTheme(Color color) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color, width: 1.5),
        minimumSize: const Size(double.infinity, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle:
            GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  static CardThemeData _buildCardTheme(Color color) {
    return CardThemeData(
      color: color,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
    );
  }

  static InputDecorationTheme _buildInputTheme(Color primary, Color muted) {
    return InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: muted),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: primary, width: 2),
      ),
      hintStyle: GoogleFonts.poppins(fontSize: 14, color: muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
