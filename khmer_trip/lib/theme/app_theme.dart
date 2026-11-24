import 'package:flutter/material.dart';

class AppColors {
  static const Color background = Color(0xFFFAF5F0);
  static const Color primary = Color(0xFF9B4827);
  static const Color primaryDark = Color(0xFF6F3A25);
  static const Color primaryLight = Color(0xFFF3E2D8);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE8DDD2);
  static const Color text = Color(0xFF38291F);
  static const Color secondaryText = Color(0xFF82766D);
  static const Color natureGreen = Color(0xFF315F50);
  static const Color natureGreenLight = Color(0xFFE3EDE7);
  static const Color amber = Color(0xFFD99B4A);
  static const Color shadow = Color(0x14000000);
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
}

class AppRadius {
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 30;
  static const double pill = 999;
}

class AppTextStyles {
  static const List<String> _serifFallback = <String>['Times New Roman', 'serif'];

  static const TextStyle display = TextStyle(
    fontFamily: 'Georgia',
    fontFamilyFallback: _serifFallback,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
    height: 1.12,
  );

  static const TextStyle heading = TextStyle(
    fontFamily: 'Georgia',
    fontFamilyFallback: _serifFallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.text,
    height: 1.18,
  );

  static const TextStyle subheading = TextStyle(
    fontFamily: 'Georgia',
    fontFamilyFallback: _serifFallback,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
    height: 1.2,
  );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    color: AppColors.text,
    height: 1.45,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    color: AppColors.secondaryText,
    height: 1.35,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11,
    color: AppColors.secondaryText,
    height: 1.3,
  );

  static const TextStyle label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.text,
  );

  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.1,
  );
}

class AppTheme {
  static ThemeData get light {
    const BorderSide borderSide = BorderSide(color: AppColors.border);

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.natureGreen,
        onSecondary: Colors.white,
        surface: AppColors.card,
        onSurface: AppColors.text,
        error: const Color(0xFFB23B2E),
        onError: Colors.white,
      ).copyWith(outline: AppColors.border),
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.display,
        displayMedium: AppTextStyles.heading,
        displaySmall: AppTextStyles.subheading,
        bodyLarge: AppTextStyles.body,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.bodySmall,
        labelLarge: AppTextStyles.button,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.text),
        titleTextStyle: AppTextStyles.subheading,
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.md)),
          side: borderSide,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        hintStyle: AppTextStyles.bodySmall,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: borderSide,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: borderSide,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(48),
          side: borderSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.card,
        selectedColor: AppColors.primary,
        disabledColor: AppColors.background,
        showCheckmark: false,
        side: borderSide,
        labelStyle: AppTextStyles.label,
        secondaryLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: AppColors.text, size: 20),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        linearTrackColor: AppColors.primaryLight,
      ),
    );
  }
}
