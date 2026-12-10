import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.midnightBlue, // #052659
      onPrimary: AppColors.pastelSky, // #C1E8FF
      primaryContainer: AppColors.pastelSky, // #C1E8FF
      onPrimaryContainer: AppColors.deepNavy, // #021024
      secondary: AppColors.steelBlue, // #5483B3
      onSecondary: Colors.white,
      secondaryContainer: AppColors.lightSurfaceContainer,
      onSecondaryContainer: AppColors.midnightBlue,
      tertiary: AppColors.icePeriwinkle, // #7DA0CA
      onTertiary: AppColors.deepNavy,
      tertiaryContainer: Color(0xFFE1EFFA),
      onTertiaryContainer: AppColors.deepNavy,
      error: Color(0xFFB8324A),
      onError: Colors.white,
      errorContainer: Color(0xFFFCE2E6),
      onErrorContainer: Color(0xFF6E1425),
      surface: AppColors.lightBackground,
      onSurface: AppColors.deepNavy, // #021024
      surfaceContainerLowest: AppColors.lightSurface,
      surfaceContainerLow: AppColors.lightSurface,
      surfaceContainer: AppColors.lightSurfaceContainer,
      surfaceContainerHigh: Color(0xFFD9ECFA),
      surfaceContainerHighest: Color(0xFFCCE3F5),
      onSurfaceVariant: AppColors.slateBlue,
      outline: AppColors.icePeriwinkle, // #7DA0CA
      outlineVariant: AppColors.lightBorder,
      shadow: Color(0x14021024),
      scrim: Color(0x66021024),
      inverseSurface: AppColors.deepNavy,
      onInverseSurface: AppColors.pastelSky,
      inversePrimary: AppColors.pastelSky,
    );

    return _buildTheme(
      colorScheme,
      AppStatusColors.light,
      AppBrandTheme.light,
    );
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.pastelSky, // #C1E8FF
      onPrimary: AppColors.deepNavy, // #021024
      primaryContainer: AppColors.midnightBlue, // #052659
      onPrimaryContainer: AppColors.pastelSky, // #C1E8FF
      secondary: AppColors.icePeriwinkle, // #7DA0CA
      onSecondary: AppColors.deepNavy,
      secondaryContainer: AppColors.slateBlue,
      onSecondaryContainer: AppColors.pastelSky,
      tertiary: AppColors.steelBlue, // #5483B3
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFF17355C),
      onTertiaryContainer: AppColors.pastelSky,
      error: Color(0xFFF59AA9),
      onError: Color(0xFF4A0B17),
      errorContainer: Color(0xFF5E1926),
      onErrorContainer: Color(0xFFFFD9DF),
      surface: AppColors.deepNavy, // #021024
      onSurface: Color(0xFFEAF5FF),
      surfaceContainerLowest: Color(0xFF010B19),
      surfaceContainerLow: AppColors.midnightBlue, // #052659
      surfaceContainer: AppColors.darkSurfaceContainer,
      surfaceContainerHigh: Color(0xFF122B4F),
      surfaceContainerHighest: AppColors.slateBlue,
      onSurfaceVariant: AppColors.icePeriwinkle, // #7DA0CA
      outline: AppColors.steelBlue, // #5483B3
      outlineVariant: AppColors.darkBorder,
      shadow: Colors.black54,
      scrim: Colors.black87,
      inverseSurface: AppColors.pastelSky,
      onInverseSurface: AppColors.deepNavy,
      inversePrimary: AppColors.midnightBlue,
    );

    return _buildTheme(
      colorScheme,
      AppStatusColors.dark,
      AppBrandTheme.dark,
    );
  }

  static ThemeData light() => lightTheme;
  static ThemeData dark() => darkTheme;

  static ThemeData _buildTheme(
    ColorScheme scheme,
    AppStatusColors statusColors,
    AppBrandTheme brandTheme,
  ) {
    final isDark = scheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.midnightBlue : AppColors.lightSurface;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [statusColors, brandTheme],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: AppColors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        hintStyle:
            TextStyle(color: scheme.onSurfaceVariant.withValues(alpha: 0.7)),
        prefixIconColor: scheme.secondary,
        suffixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardColor,
        selectedColor: scheme.primaryContainer,
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: TextStyle(
          color: scheme.onPrimaryContainer,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: AppColors.transparent,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color:
                selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          );
        }),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.midnightBlue,
        contentTextStyle: const TextStyle(color: AppColors.pastelSky),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: AppColors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: AppColors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
      ),
    );
  }
}
