import 'package:flutter/material.dart';

/// Mounjaro Takip uygulamasının koyu turuncu-siyah gradient ve
/// pozitif açık yeşil vurgulu tasarım sistemi.
class AppColors {
  AppColors._();

  // Gradient ve arka plan tonları
  static const Color orangeGlow = Color(0xFFFF6B00);
  static const Color orangeDeep = Color(0xFFC2410C);
  static const Color orangeDark = Color(0xFF3A1407);
  static const Color espressoBlack = Color(0xFF140A05);
  static const Color obsidianBlack = Color(0xFF08080A);

  // Kart ve yüzeyler
  static const Color cardSurface = Color(0xCC18120F);
  static const Color cardSurfaceElevated = Color(0xE6221915);
  static const Color cardBorder = Color(0x1FFFFFFF);
  static const Color navBarSurface = Color(0xF2100B09);

  // Vurgular
  static const Color accentOrange = Color(0xFFFF6B00);
  static const Color accentOrangeSoft = Color(0xFFFB923C);
  static const Color positiveGreen = Color(0xFF4ADE80);
  static const Color positiveGreenLight = Color(0xFF86EFAC);
  static const Color warningAmber = Color(0xFFFBBF24);
  static const Color dangerCoral = Color(0xFFF87171);

  // Metinler
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFC2B7B0);
  static const Color textMuted = Color(0xFF8A7E77);
}

class AppGradients {
  AppGradients._();

  /// Ana ekranların koyu turuncu-siyah dikey arka plan geçişi.
  static const LinearGradient mainBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.orangeDark,
      AppColors.espressoBlack,
      AppColors.obsidianBlack,
    ],
    stops: [0.0, 0.35, 1.0],
  );

  /// Öne çıkan geri sayım ve hero kartlar için sıcak turuncu-siyah gradient.
  static const LinearGradient heroCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE05308),
      Color(0xFF7C2D12),
      Color(0xFF1F110B),
    ],
    stops: [0.0, 0.5, 1.0],
  );

  /// Pozitif ilerleme vurgusu için ince yeşil-koyu gradient.
  static const LinearGradient positiveHighlight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x334ADE80),
      Color(0x1418120F),
    ],
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.obsidianBlack,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accentOrange,
        onPrimary: Colors.white,
        secondary: AppColors.positiveGreen,
        onSecondary: AppColors.obsidianBlack,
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
          fontSize: 22,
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
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.06),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accentOrange, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentOrange,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navBarSurface,
        indicatorColor: AppColors.accentOrange.withValues(alpha: 0.22),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.accentOrangeSoft : AppColors.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected ? AppColors.accentOrange : AppColors.textMuted,
          );
        }),
      ),
    );
  }
}
