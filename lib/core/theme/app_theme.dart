import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static const SystemUiOverlayStyle systemOverlay = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.cream,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: Colors.transparent,
  );

  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.lavender,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.lavenderDeep,
        onPrimary: Colors.white,
        primaryContainer: AppColors.lavenderSoft,
        onPrimaryContainer: AppColors.ink,
        secondary: AppColors.blush,
        onSecondary: AppColors.ink,
        secondaryContainer: AppColors.blushSoft,
        onSecondaryContainer: AppColors.ink,
        tertiary: AppColors.sage,
        onTertiary: AppColors.ink,
        surface: AppColors.cream,
        onSurface: AppColors.ink,
        outline: AppColors.line,
        error: AppColors.danger,
      ),
      scaffoldBackgroundColor: AppColors.cream,
      splashFactory: InkRipple.splashFactory,
    );

    const serif = TextStyle(
      fontFamily: 'serif',
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
      height: 1.25,
    );

    final textTheme = base.textTheme.copyWith(
      displayLarge: serif.copyWith(fontSize: 44, letterSpacing: 1.2),
      displayMedium: serif.copyWith(fontSize: 36, letterSpacing: 0.8),
      displaySmall: serif.copyWith(fontSize: 30, letterSpacing: 0.5),
      headlineLarge: serif.copyWith(fontSize: 28),
      headlineMedium: serif.copyWith(fontSize: 24),
      headlineSmall: serif.copyWith(fontSize: 21),
      titleLarge: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        height: 1.35,
        letterSpacing: 0.1,
      ),
      titleMedium: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
        height: 1.4,
      ),
      titleSmall: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.inkSoft,
        height: 1.4,
      ),
      bodyLarge: const TextStyle(
        fontSize: 16,
        color: AppColors.ink,
        height: 1.7,
        letterSpacing: 0.15,
      ),
      bodyMedium: const TextStyle(
        fontSize: 14,
        color: AppColors.inkSoft,
        height: 1.65,
        letterSpacing: 0.1,
      ),
      bodySmall: const TextStyle(
        fontSize: 12,
        color: AppColors.inkFaint,
        height: 1.55,
        letterSpacing: 0.1,
      ),
      labelLarge: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
      labelMedium: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
      labelSmall: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.8,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: systemOverlay,
        iconTheme: IconThemeData(color: AppColors.ink, size: 22),
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.inkSoft, size: 22),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 0.8,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.lavenderDeep,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.lavenderSoft,
          disabledForegroundColor: AppColors.inkFaint,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.25,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.lavenderInk,
          minimumSize: const Size(0, 50),
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.lavenderInk,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withOpacity(0.55),
        hintStyle: const TextStyle(color: AppColors.inkFaint),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.white, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.lavender, width: 1.2),
        ),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: AppColors.lavenderDeep,
        inactiveTrackColor: AppColors.lavenderSoft,
        thumbColor: AppColors.paper,
        overlayColor: AppColors.lavender.withOpacity(0.12),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        contentTextStyle: const TextStyle(color: AppColors.paper),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        insetPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        modalBarrierColor: Color(0x3D2A2333),
        showDragHandle: false,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(fontSize: 14, color: AppColors.ink),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.lavenderDeep,
        linearTrackColor: AppColors.lavenderSoft,
        circularTrackColor: AppColors.lavenderSoft,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
