import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';
import 'app_typography.dart';

abstract final class NexusTheme {
  static const double radiusS = 8;
  static const double radiusM = 12;
  static const double radiusL = 16;
  static const double radiusXL = 24;
  static const double radiusRound = 100;

  // ────────────────────────────────────────────────────────────
  // DARK THEME
  // ────────────────────────────────────────────────────────────
  static ThemeData get dark {
    final colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: NexusColors.brand,
      onPrimary: Colors.white,
      primaryContainer: NexusColors.brandDark,
      onPrimaryContainer: NexusColors.brandLight,
      secondary: NexusColors.accent,
      onSecondary: NexusColors.darkTextInverse,
      secondaryContainer: NexusColors.accent.withAlpha(40),
      onSecondaryContainer: NexusColors.accent,
      tertiary: NexusColors.accentWarm,
      onTertiary: Colors.white,
      error: NexusColors.error,
      onError: Colors.white,
      surface: NexusColors.darkSurface,
      onSurface: NexusColors.darkTextPrimary,
      surfaceContainerHighest: NexusColors.darkSurfaceVariant,
      onSurfaceVariant: NexusColors.darkTextSecondary,
      outline: NexusColors.darkBorder,
      outlineVariant: NexusColors.darkDivider,
      shadow: Colors.black54,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: NexusColors.darkBg,
      textTheme: NexusTypography.textTheme(NexusColors.darkTextPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: NexusColors.darkBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: NexusTypography.headlineSmall.copyWith(
          color: NexusColors.darkTextPrimary,
        ),
        iconTheme: const IconThemeData(color: NexusColors.darkTextPrimary),
        systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: NexusColors.darkBg,
        ),
      ),
      cardTheme: CardThemeData(
        color: NexusColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
          side: const BorderSide(color: NexusColors.darkBorder, width: 0.5),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: NexusColors.darkDivider,
        thickness: 0.5,
        space: 0,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: NexusColors.darkSurface,
        selectedItemColor: NexusColors.brand,
        unselectedItemColor: NexusColors.darkTextTertiary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: NexusTypography.labelSmall,
        unselectedLabelStyle: NexusTypography.labelSmall,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: NexusColors.darkSurface,
        indicatorColor: NexusColors.brand.withAlpha(40),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return NexusTypography.labelSmall.copyWith(color: NexusColors.brand);
          }
          return NexusTypography.labelSmall
              .copyWith(color: NexusColors.darkTextTertiary);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: NexusColors.brand, size: 24);
          }
          return const IconThemeData(
              color: NexusColors.darkTextTertiary, size: 24);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NexusColors.darkSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide:
              const BorderSide(color: NexusColors.darkBorder, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: NexusColors.brand, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: NexusColors.error, width: 1),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: NexusTypography.bodyMedium
            .copyWith(color: NexusColors.darkTextTertiary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: NexusColors.brand,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusM),
          ),
          textStyle: NexusTypography.labelLarge
              .copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: NexusColors.brand,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusM),
          ),
          textStyle: NexusTypography.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: NexusColors.brand,
          side: const BorderSide(color: NexusColors.brand, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusM),
          ),
          textStyle: NexusTypography.labelLarge
              .copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: NexusColors.brand,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: NexusColors.darkSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        dragHandleColor: NexusColors.darkTextTertiary,
        dragHandleSize: Size(36, 4),
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: NexusColors.darkCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusXL),
        ),
        titleTextStyle: NexusTypography.headlineSmall
            .copyWith(color: NexusColors.darkTextPrimary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: NexusColors.darkSurfaceVariant,
        contentTextStyle:
            NexusTypography.bodyMedium.copyWith(color: NexusColors.darkTextPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: NexusColors.darkSurfaceVariant,
        selectedColor: NexusColors.brand.withAlpha(40),
        side: const BorderSide(color: NexusColors.darkBorder, width: 0.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusRound),
        ),
        labelStyle: NexusTypography.labelMedium,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return NexusColors.brand;
          return NexusColors.darkTextTertiary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return NexusColors.brand.withAlpha(60);
          }
          return NexusColors.darkSurfaceVariant;
        }),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: NexusColors.brand,
        linearTrackColor: NexusColors.darkSurfaceVariant,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: NexusColors.darkCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
          side: const BorderSide(color: NexusColors.darkBorder, width: 0.5),
        ),
        textStyle: NexusTypography.bodyMedium,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: NexusColors.darkSurfaceVariant,
          borderRadius: BorderRadius.circular(radiusS),
        ),
        textStyle:
            NexusTypography.bodySmall.copyWith(color: NexusColors.darkTextPrimary),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
        ),
        titleTextStyle: NexusTypography.titleMedium
            .copyWith(color: NexusColors.darkTextPrimary),
        subtitleTextStyle: NexusTypography.bodySmall
            .copyWith(color: NexusColors.darkTextSecondary),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: NexusColors.brand,
        unselectedLabelColor: NexusColors.darkTextTertiary,
        indicatorColor: NexusColors.brand,
        labelStyle: NexusTypography.labelLarge,
        unselectedLabelStyle: NexusTypography.labelLarge,
        dividerHeight: 0,
      ),
    );
  }

  // ────────────────────────────────────────────────────────────
  // LIGHT THEME
  // ────────────────────────────────────────────────────────────
  static ThemeData get light {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: NexusColors.brand,
      onPrimary: Colors.white,
      primaryContainer: NexusColors.brandLight.withAlpha(40),
      onPrimaryContainer: NexusColors.brandDark,
      secondary: NexusColors.accent,
      onSecondary: Colors.white,
      secondaryContainer: NexusColors.accent.withAlpha(30),
      onSecondaryContainer: NexusColors.accent,
      tertiary: NexusColors.accentWarm,
      onTertiary: Colors.white,
      error: NexusColors.error,
      onError: Colors.white,
      surface: NexusColors.lightSurface,
      onSurface: NexusColors.lightTextPrimary,
      surfaceContainerHighest: NexusColors.lightSurfaceVariant,
      onSurfaceVariant: NexusColors.lightTextSecondary,
      outline: NexusColors.lightBorder,
      outlineVariant: NexusColors.lightDivider,
      shadow: Colors.black12,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: NexusColors.lightBg,
      textTheme: NexusTypography.textTheme(NexusColors.lightTextPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: NexusColors.lightBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: NexusTypography.headlineSmall.copyWith(
          color: NexusColors.lightTextPrimary,
        ),
        iconTheme: const IconThemeData(color: NexusColors.lightTextPrimary),
        systemOverlayStyle: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: NexusColors.lightBg,
        ),
      ),
      cardTheme: CardThemeData(
        color: NexusColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
          side: const BorderSide(color: NexusColors.lightBorder, width: 0.5),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: NexusColors.lightDivider,
        thickness: 0.5,
        space: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: NexusColors.lightSurface,
        indicatorColor: NexusColors.brand.withAlpha(30),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return NexusTypography.labelSmall.copyWith(color: NexusColors.brand);
          }
          return NexusTypography.labelSmall
              .copyWith(color: NexusColors.lightTextTertiary);
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: NexusColors.brand, size: 24);
          }
          return const IconThemeData(
              color: NexusColors.lightTextTertiary, size: 24);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NexusColors.lightSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide:
              const BorderSide(color: NexusColors.lightBorder, width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusM),
          borderSide: const BorderSide(color: NexusColors.brand, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: NexusTypography.bodyMedium
            .copyWith(color: NexusColors.lightTextTertiary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: NexusColors.brand,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusM),
          ),
          textStyle: NexusTypography.labelLarge
              .copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: NexusColors.brand,
          textStyle: NexusTypography.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: NexusColors.brand,
          side: const BorderSide(color: NexusColors.brand, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusM),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: NexusColors.brand,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusL),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: NexusColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        dragHandleColor: NexusColors.lightTextTertiary,
        dragHandleSize: Size(36, 4),
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: NexusColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusXL),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: NexusColors.lightTextPrimary,
        contentTextStyle:
            NexusTypography.bodyMedium.copyWith(color: NexusColors.lightSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusM),
        ),
        titleTextStyle: NexusTypography.titleMedium
            .copyWith(color: NexusColors.lightTextPrimary),
        subtitleTextStyle: NexusTypography.bodySmall
            .copyWith(color: NexusColors.lightTextSecondary),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: NexusColors.brand,
        unselectedLabelColor: NexusColors.lightTextTertiary,
        indicatorColor: NexusColors.brand,
        dividerHeight: 0,
      ),
    );
  }
}
