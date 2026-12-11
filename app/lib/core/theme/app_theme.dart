import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Light-only, RTL-ready application theme using Noto Kufi Arabic everywhere.
abstract final class AppTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final kufiTheme = GoogleFonts.notoKufiArabicTextTheme(base.textTheme);
    final fontFamily = GoogleFonts.notoKufiArabic().fontFamily;

    final textTheme = kufiTheme.copyWith(
      displayLarge: kufiTheme.displayLarge?.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
      ),
      displayMedium: kufiTheme.displayMedium?.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
      ),
      displaySmall: kufiTheme.displaySmall?.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
      ),
      headlineLarge: kufiTheme.headlineLarge?.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: kufiTheme.headlineMedium?.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
      ),
      headlineSmall: kufiTheme.headlineSmall?.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: kufiTheme.titleLarge?.copyWith(
        color: AppColors.primary,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: kufiTheme.titleMedium?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: kufiTheme.titleSmall?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: kufiTheme.bodyLarge?.copyWith(color: AppColors.textPrimary),
      bodyMedium: kufiTheme.bodyMedium?.copyWith(color: AppColors.textPrimary),
      bodySmall: kufiTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
      labelLarge: kufiTheme.labelLarge?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: kufiTheme.labelMedium?.copyWith(
        color: AppColors.textSecondary,
      ),
      labelSmall: kufiTheme.labelSmall?.copyWith(
        color: AppColors.textSecondary,
      ),
    );

    final borderRadiusInput = BorderRadius.circular(12);
    final borderRadiusCard = BorderRadius.circular(16);

    return base.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.background,
        secondary: AppColors.info,
        onSecondary: AppColors.background,
        surface: AppColors.background,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
        onError: AppColors.background,
        surfaceContainerLowest: AppColors.background,
        surfaceContainerLow: AppColors.surfaceBlue,
        surfaceContainer: AppColors.surfaceBlue,
        surfaceContainerHigh: AppColors.surfaceMint,
        outlineVariant: AppColors.textSecondary,
      ),
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.primary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontFamily: fontFamily,
        ),
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        shape: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadiusCard,
          side: BorderSide(color: AppColors.border),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          elevation: 0,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: borderRadiusInput),
          textStyle: textTheme.labelLarge?.copyWith(
            color: AppColors.background,
            fontWeight: FontWeight.w700,
            fontFamily: fontFamily,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          elevation: 0,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: borderRadiusInput),
          textStyle: textTheme.labelLarge?.copyWith(
            color: AppColors.background,
            fontWeight: FontWeight.w700,
            fontFamily: fontFamily,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          backgroundColor: AppColors.background,
          side: BorderSide(color: AppColors.border),
          minimumSize: const Size(0, 42),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: borderRadiusInput),
          textStyle: textTheme.labelLarge?.copyWith(
            color: AppColors.textPrimary,
            fontFamily: fontFamily,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(borderRadius: borderRadiusInput),
          textStyle: textTheme.labelLarge?.copyWith(
            color: AppColors.primary,
            fontFamily: fontFamily,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceBlue,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.textSecondary,
        ),
        border: OutlineInputBorder(
          borderRadius: borderRadiusInput,
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadiusInput,
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadiusInput,
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadiusInput,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadiusInput,
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.background,
        selectedColor: AppColors.surfaceBlue,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadiusInput,
          side: BorderSide(color: AppColors.border),
        ),
        side: BorderSide(color: AppColors.border),
        labelStyle: textTheme.bodySmall?.copyWith(
          color: AppColors.textPrimary,
          fontFamily: fontFamily,
          fontWeight: FontWeight.w600,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: AppColors.border,
        labelStyle: textTheme.labelLarge?.copyWith(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle:
            textTheme.labelMedium?.copyWith(fontFamily: fontFamily),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.surfaceBlue,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.textPrimary,
          fontFamily: fontFamily,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadiusInput,
          side: BorderSide(color: AppColors.border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: borderRadiusCard),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
