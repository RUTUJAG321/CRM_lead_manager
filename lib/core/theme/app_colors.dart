import 'package:flutter/material.dart';
import '../../features/leads/domain/lead_status.dart';

/// Core palette tokens:
/// #021024 Deep Abyssal Navy
/// #052659 Midnight Royal Navy
/// #2D4463 Slate Steel Blue
/// #5483B3 Cerulean Steel Blue
/// #7DA0CA Soft Periwinkle Ice
/// #C1E8FF Frosted Pastel Sky Blue
class AppColors {
  AppColors._();

  static const Color transparent = Color(0x00000000);

  // Core Brand Swatches
  static const Color deepNavy = Color(0xFF021024);
  static const Color midnightBlue = Color(0xFF052659);
  static const Color slateBlue = Color(0xFF2D4463);
  static const Color steelBlue = Color(0xFF5483B3);
  static const Color icePeriwinkle = Color(0xFF7DA0CA);
  static const Color pastelSky = Color(0xFFC1E8FF);

  // Light Mode Surfaces & Borders
  static const Color lightBackground = Color(0xFFF3F9FE);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainer = Color(0xFFE7F4FD);
  static const Color lightBorder = Color(0xFFD0E4F5);

  // Dark Mode Surfaces & Borders
  static const Color darkSurfaceContainer = Color(0xFF091E3D);
  static const Color darkBorder = Color(0xFF1C3A66);
}

@immutable
class StatusColorPair {
  const StatusColorPair({
    required this.background,
    required this.foreground,
    required this.border,
  });

  final Color background;
  final Color foreground;
  final Color border;

  StatusColorPair copyWith({
    Color? background,
    Color? foreground,
    Color? border,
  }) {
    return StatusColorPair(
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      border: border ?? this.border,
    );
  }

  static StatusColorPair lerp(
    StatusColorPair a,
    StatusColorPair b,
    double t,
  ) {
    return StatusColorPair(
      background: Color.lerp(a.background, b.background, t)!,
      foreground: Color.lerp(a.foreground, b.foreground, t)!,
      border: Color.lerp(a.border, b.border, t)!,
    );
  }
}

@immutable
class AppStatusColors extends ThemeExtension<AppStatusColors> {
  const AppStatusColors({
    required this.newLead,
    required this.contacted,
    required this.interested,
    required this.converted,
    required this.lost,
    required this.offlineBanner,
  });

  final StatusColorPair newLead;
  final StatusColorPair contacted;
  final StatusColorPair interested;
  final StatusColorPair converted;
  final StatusColorPair lost;
  final StatusColorPair offlineBanner;

  static const AppStatusColors light = AppStatusColors(
    newLead: StatusColorPair(
      background: Color(0xFFE1F2FE),
      foreground: Color(0xFF052659),
      border: Color(0xFF9AC9ED),
    ),
    contacted: StatusColorPair(
      background: Color(0xFFE0F4F6),
      foreground: Color(0xFF155E6B),
      border: Color(0xFF9CD4DC),
    ),
    interested: StatusColorPair(
      background: Color(0xFFFEF1DF),
      foreground: Color(0xFF8C4C10),
      border: Color(0xFFF6CFA1),
    ),
    converted: StatusColorPair(
      background: Color(0xFFE0F5EA),
      foreground: Color(0xFF175E3B),
      border: Color(0xFF9DD9BA),
    ),
    lost: StatusColorPair(
      background: Color(0xFFFCE2E6),
      foreground: Color(0xFF8C1D30),
      border: Color(0xFFF0A8B4),
    ),
    offlineBanner: StatusColorPair(
      background: Color(0xFFFEF1DF),
      foreground: Color(0xFF021024),
      border: Color(0xFFF6CFA1),
    ),
  );

  static const AppStatusColors dark = AppStatusColors(
    newLead: StatusColorPair(
      background: Color(0xFF0E2F5E),
      foreground: Color(0xFFC1E8FF),
      border: Color(0xFF5483B3),
    ),
    contacted: StatusColorPair(
      background: Color(0xFF103845),
      foreground: Color(0xFF8EE0EE),
      border: Color(0xFF2B6B7D),
    ),
    interested: StatusColorPair(
      background: Color(0xFF3E2914),
      foreground: Color(0xFFFFCA8A),
      border: Color(0xFF7D5328),
    ),
    converted: StatusColorPair(
      background: Color(0xFF113827),
      foreground: Color(0xFF8BE0B5),
      border: Color(0xFF276B4C),
    ),
    lost: StatusColorPair(
      background: Color(0xFF471822),
      foreground: Color(0xFFF59AA9),
      border: Color(0xFF853142),
    ),
    offlineBanner: StatusColorPair(
      background: Color(0xFF3E2914),
      foreground: Color(0xFFFFD8A8),
      border: Color(0xFF7D5328),
    ),
  );

  StatusColorPair forStatus(LeadStatus status) {
    return switch (status) {
      LeadStatus.newLead => newLead,
      LeadStatus.contacted => contacted,
      LeadStatus.interested => interested,
      LeadStatus.converted => converted,
      LeadStatus.lost => lost,
    };
  }

  @override
  AppStatusColors copyWith({
    StatusColorPair? newLead,
    StatusColorPair? contacted,
    StatusColorPair? interested,
    StatusColorPair? converted,
    StatusColorPair? lost,
    StatusColorPair? offlineBanner,
  }) {
    return AppStatusColors(
      newLead: newLead ?? this.newLead,
      contacted: contacted ?? this.contacted,
      interested: interested ?? this.interested,
      converted: converted ?? this.converted,
      lost: lost ?? this.lost,
      offlineBanner: offlineBanner ?? this.offlineBanner,
    );
  }

  @override
  AppStatusColors lerp(ThemeExtension<AppStatusColors>? other, double t) {
    if (other is! AppStatusColors) return this;
    return AppStatusColors(
      newLead: StatusColorPair.lerp(newLead, other.newLead, t),
      contacted: StatusColorPair.lerp(contacted, other.contacted, t),
      interested: StatusColorPair.lerp(interested, other.interested, t),
      converted: StatusColorPair.lerp(converted, other.converted, t),
      lost: StatusColorPair.lerp(lost, other.lost, t),
      offlineBanner:
          StatusColorPair.lerp(offlineBanner, other.offlineBanner, t),
    );
  }
}

@immutable
class AppBrandTheme extends ThemeExtension<AppBrandTheme> {
  const AppBrandTheme({
    required this.buttonGradientStart,
    required this.buttonGradientEnd,
    required this.buttonForeground,
    required this.splashGradientStart,
    required this.splashGradientEnd,
    required this.splashForeground,
  });

  final Color buttonGradientStart;
  final Color buttonGradientEnd;
  final Color buttonForeground;
  final Color splashGradientStart;
  final Color splashGradientEnd;
  final Color splashForeground;

  LinearGradient get buttonGradient => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [buttonGradientStart, buttonGradientEnd],
      );

  LinearGradient get splashGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [splashGradientStart, splashGradientEnd],
      );

  static const AppBrandTheme light = AppBrandTheme(
    buttonGradientStart: AppColors.midnightBlue,
    buttonGradientEnd: AppColors.steelBlue,
    buttonForeground: AppColors.pastelSky,
    splashGradientStart: AppColors.deepNavy,
    splashGradientEnd: AppColors.midnightBlue,
    splashForeground: AppColors.pastelSky,
  );

  static const AppBrandTheme dark = AppBrandTheme(
    buttonGradientStart: AppColors.pastelSky,
    buttonGradientEnd: AppColors.icePeriwinkle,
    buttonForeground: AppColors.deepNavy,
    splashGradientStart: AppColors.deepNavy,
    splashGradientEnd: AppColors.midnightBlue,
    splashForeground: AppColors.pastelSky,
  );

  @override
  AppBrandTheme copyWith({
    Color? buttonGradientStart,
    Color? buttonGradientEnd,
    Color? buttonForeground,
    Color? splashGradientStart,
    Color? splashGradientEnd,
    Color? splashForeground,
  }) {
    return AppBrandTheme(
      buttonGradientStart: buttonGradientStart ?? this.buttonGradientStart,
      buttonGradientEnd: buttonGradientEnd ?? this.buttonGradientEnd,
      buttonForeground: buttonForeground ?? this.buttonForeground,
      splashGradientStart: splashGradientStart ?? this.splashGradientStart,
      splashGradientEnd: splashGradientEnd ?? this.splashGradientEnd,
      splashForeground: splashForeground ?? this.splashForeground,
    );
  }

  @override
  AppBrandTheme lerp(ThemeExtension<AppBrandTheme>? other, double t) {
    if (other is! AppBrandTheme) return this;
    return AppBrandTheme(
      buttonGradientStart:
          Color.lerp(buttonGradientStart, other.buttonGradientStart, t)!,
      buttonGradientEnd:
          Color.lerp(buttonGradientEnd, other.buttonGradientEnd, t)!,
      buttonForeground: Color.lerp(buttonForeground, other.buttonForeground, t)!,
      splashGradientStart:
          Color.lerp(splashGradientStart, other.splashGradientStart, t)!,
      splashGradientEnd:
          Color.lerp(splashGradientEnd, other.splashGradientEnd, t)!,
      splashForeground: Color.lerp(splashForeground, other.splashForeground, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppStatusColors get statusColors {
    final theme = Theme.of(this);
    return theme.extension<AppStatusColors>() ??
        (theme.brightness == Brightness.dark
            ? AppStatusColors.dark
            : AppStatusColors.light);
  }

  AppBrandTheme get brandTheme {
    final theme = Theme.of(this);
    return theme.extension<AppBrandTheme>() ??
        (theme.brightness == Brightness.dark
            ? AppBrandTheme.dark
            : AppBrandTheme.light);
  }
}
