import 'package:flutter/material.dart';

/// Sakin, mat koyu zemin ve adaçayı/zümrüt yeşili vurgulu tasarım sistemi.
class AppColors {
  AppColors._();

  // Zemin ve mat kart yüzeyleri
  static const Color background = Color(0xFF0D1110);
  static const Color navBarSurface = Color(0xFF111514);
  static const Color cardSurface = Color(0xFF181E1C);
  static const Color cardSurfaceElevated = Color(0xFF1F2724);
  static const Color cardBorder = Color(0xFF242C29);

  // Yeşil vurgular
  static const Color accentGreen = Color(0xFF10B981);
  static const Color positiveGreen = Color(0xFF34D399);
  static const Color positiveGreenLight = Color(0xFF6EE7B7);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color dangerCoral = Color(0xFFF87171);

  // Metinler
  static const Color textPrimary = Color(0xFFF5F7F6);
  static const Color textSecondary = Color(0xFF9CA8A3);
  static const Color textMuted = Color(0xFF6B7772);

  // Geriye dönük uyumluluk takma adları (tüm ekranlar yeşil palete döner)
  static const Color espressoBlack = cardSurfaceElevated;
  static const Color obsidianBlack = background;
  static const Color accentOrange = accentGreen;
  static const Color accentOrangeSoft = positiveGreen;
}

class AppGradients {
  AppGradients._();

  static const LinearGradient mainBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.background,
      AppColors.background,
    ],
  );

  static const LinearGradient heroCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1B2723),
      Color(0xFF181E1C),
    ],
  );

  static const LinearGradient positiveHighlight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x1F34D399),
      Color(0xFF181E1C),
    ],
  );
}

class AppTextStyles {
  AppTextStyles._();

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static TextStyle numeric({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.textPrimary,
    double? height,
  }) {
    return TextStyle(
      fontFamily: 'PlusJakartaSans',
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFeatures: tabular,
    );
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accentGreen,
        onPrimary: AppColors.background,
        secondary: AppColors.positiveGreen,
        onSecondary: AppColors.background,
        surface: AppColors.cardSurface,
        onSurface: AppColors.textPrimary,
        error: AppColors.dangerCoral,
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 21,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      textTheme: base.textTheme.apply(
        fontFamily: 'PlusJakartaSans',
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardSurfaceElevated,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppColors.positiveGreen, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentGreen,
          foregroundColor: AppColors.background,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navBarSurface,
        elevation: 0,
        height: 64,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.positiveGreen : AppColors.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 23,
            color: isSelected ? AppColors.positiveGreen : AppColors.textMuted,
          );
        }),
      ),
    );
  }
}
