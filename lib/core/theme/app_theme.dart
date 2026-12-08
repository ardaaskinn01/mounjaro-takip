import 'package:flutter/material.dart';

/// Tatlı, pespembe pastel tonlu ve pozitif verilerde ferah yeşil
/// vurgulu tasarım sistemi.
class AppColors {
  AppColors._();

  // Pespembe pastel zemin ve kart yüzeyleri
  static const Color background = Color(0xFFFFF0F6);
  static const Color backgroundBottom = Color(0xFFFFE4F0);
  static const Color navBarSurface = Color(0xFFFFF7FA);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color cardSurfaceElevated = Color(0xFFFFE8F2);
  static const Color cardBorder = Color(0xFFFBCFE8);

  // Tatlı pembe & pastel vurgular
  static const Color accentPink = Color(0xFFEC4899);
  static const Color accentPinkSoft = Color(0xFFF472B6);
  static const Color accentLilac = Color(0xFFC084FC);
  static const Color accentPeach = Color(0xFFFB923C);

  // Pozitif / motive edici veriler için ferah açık yeşil tonlar
  static const Color positiveGreen = Color(0xFF10B981);
  static const Color positiveGreenLight = Color(0xFF059669);
  static const Color positiveGreenBg = Color(0xFFD1FAE5);

  // Uyarı ve hata tonları
  static const Color warningAmber = Color(0xFFD97706);
  static const Color dangerCoral = Color(0xFFE11D48);

  // Sıcak koyu erik/gül metin tonları (yüksek okunabilirlik)
  static const Color textPrimary = Color(0xFF3B1D2E);
  static const Color textSecondary = Color(0xFF7D536B);
  static const Color textMuted = Color(0xFFA67F95);

  // Geriye dönük uyumluluk takma adları
  static const Color accentGreen = accentPink;
  static const Color espressoBlack = cardSurfaceElevated;
  static const Color obsidianBlack = background;
  static const Color accentOrange = accentPink;
  static const Color accentOrangeSoft = accentPinkSoft;
}

class AppGradients {
  AppGradients._();

  static const LinearGradient mainBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.background,
      AppColors.backgroundBottom,
    ],
  );

  static const LinearGradient heroCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFFFF0F7),
    ],
  );

  static const LinearGradient positiveHighlight = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE8FFF4),
      Color(0xFFFFFFFF),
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
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accentPink,
        onPrimary: Colors.white,
        secondary: AppColors.accentPinkSoft,
        onSecondary: Colors.white,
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
          fontFamily: 'PlusJakartaSans',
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
          borderRadius: BorderRadius.circular(22),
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
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
              const BorderSide(color: AppColors.accentPink, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentPink,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navBarSurface,
        elevation: 0,
        height: 66,
        indicatorColor: AppColors.cardSurfaceElevated,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.accentPink : AppColors.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 23,
            color: isSelected ? AppColors.accentPink : AppColors.textMuted,
          );
        }),
      ),
    );
  }
}
