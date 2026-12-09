import 'package:flutter/material.dart';

/// Material 3 semantic colors adapting cleanly between Light and Dark themes.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color positive;
  final Color negative;
  final Color warning;
  final Color info;
  final Color accentNavy;
  final Color accentPurple;
  final Color cardBorder;
  final Color cardShadow;
  final Color subtleFill;

  const AppSemanticColors({
    required this.positive,
    required this.negative,
    required this.warning,
    required this.info,
    required this.accentNavy,
    required this.accentPurple,
    required this.cardBorder,
    required this.cardShadow,
    required this.subtleFill,
  });

  static const light = AppSemanticColors(
    positive: Color(0xFF01875F),
    negative: Color(0xFFD93025),
    warning: Color(0xFFB45309),
    info: Color(0xFF0284C7),
    accentNavy: Color(0xFF1E3A8A),
    accentPurple: Color(0xFF6D28D9),
    cardBorder: Color(0xFFDCE2EC),
    cardShadow: Color(0x0A0F172A),
    subtleFill: Color(0xFFF1F5F9),
  );

  static const dark = AppSemanticColors(
    positive: Color(0xFF22C55E),
    negative: Color(0xFFEF4444),
    warning: Color(0xFFF59E0B),
    info: Color(0xFF38BDF8),
    accentNavy: Color(0xFF60A5FA),
    accentPurple: Color(0xFFA78BFA),
    cardBorder: Color(0xFF273045),
    cardShadow: Color(0x26000000),
    subtleFill: Color(0xFF1A2232),
  );

  /// Ensures model-defined accent colors remain legible on light surfaces.
  Color adaptiveAccent(Color color, Brightness brightness) {
    if (brightness == Brightness.dark) return color;
    final hsl = HSLColor.fromColor(color);
    if (hsl.lightness > 0.48) {
      return hsl
          .withLightness(0.36)
          .withSaturation((hsl.saturation * 0.85).clamp(0.0, 1.0))
          .toColor();
    }
    return color;
  }

  @override
  AppSemanticColors copyWith({
    Color? positive,
    Color? negative,
    Color? warning,
    Color? info,
    Color? accentNavy,
    Color? accentPurple,
    Color? cardBorder,
    Color? cardShadow,
    Color? subtleFill,
  }) {
    return AppSemanticColors(
      positive: positive ?? this.positive,
      negative: negative ?? this.negative,
      warning: warning ?? this.warning,
      info: info ?? this.info,
      accentNavy: accentNavy ?? this.accentNavy,
      accentPurple: accentPurple ?? this.accentPurple,
      cardBorder: cardBorder ?? this.cardBorder,
      cardShadow: cardShadow ?? this.cardShadow,
      subtleFill: subtleFill ?? this.subtleFill,
    );
  }

  @override
  AppSemanticColors lerp(covariant AppSemanticColors? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      positive: Color.lerp(positive, other.positive, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
      accentNavy: Color.lerp(accentNavy, other.accentNavy, t)!,
      accentPurple: Color.lerp(accentPurple, other.accentPurple, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      subtleFill: Color.lerp(subtleFill, other.subtleFill, t)!,
    );
  }
}

extension AppThemeContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  AppSemanticColors get appColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.dark;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}

class AppTheme {
  static const Color _playGreenLight = Color(0xFF01875F);
  static const Color _playGreenDark = Color(0xFF34D399);
  static const Color _navyLight = Color(0xFF1E3A8A);
  static const Color _navyDark = Color(0xFF60A5FA);

  static ThemeData light() {
    final base = ColorScheme.fromSeed(
      seedColor: _playGreenLight,
      brightness: Brightness.light,
    );

    final colorScheme = base.copyWith(
      primary: _playGreenLight,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFD1FAE5),
      onPrimaryContainer: const Color(0xFF064E3B),
      secondary: _navyLight,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFDBEAFE),
      onSecondaryContainer: const Color(0xFF1E3A8A),
      tertiary: const Color(0xFF0284C7),
      onTertiary: Colors.white,
      surface: const Color(0xFFF8FAFC),
      onSurface: const Color(0xFF111827),
      onSurfaceVariant: const Color(0xFF4B5563),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF9FAFB),
      surfaceContainer: const Color(0xFFFFFFFF),
      surfaceContainerHigh: const Color(0xFFF1F5F9),
      surfaceContainerHighest: const Color(0xFFE2E8F0),
      outline: const Color(0xFFCBD5E1),
      outlineVariant: const Color(0xFFDCE2EC),
      error: const Color(0xFFD93025),
      onError: Colors.white,
    );

    return _buildTheme(colorScheme, AppSemanticColors.light);
  }

  static ThemeData dark() {
    final base = ColorScheme.fromSeed(
      seedColor: _playGreenDark,
      brightness: Brightness.dark,
    );

    final colorScheme = base.copyWith(
      primary: _playGreenDark,
      onPrimary: const Color(0xFF042F1E),
      primaryContainer: const Color(0xFF064E3B),
      onPrimaryContainer: const Color(0xFFA7F3D0),
      secondary: _navyDark,
      onSecondary: const Color(0xFF0B1F3A),
      secondaryContainer: const Color(0xFF1E3A5F),
      onSecondaryContainer: const Color(0xFFDBEAFE),
      tertiary: const Color(0xFF38BDF8),
      onTertiary: const Color(0xFF082F49),
      surface: const Color(0xFF0C1018),
      onSurface: const Color(0xFFF1F5F9),
      onSurfaceVariant: const Color(0xFF94A3B8),
      surfaceContainerLowest: const Color(0xFF080B11),
      surfaceContainerLow: const Color(0xFF121824),
      surfaceContainer: const Color(0xFF171E2C),
      surfaceContainerHigh: const Color(0xFF1F2739),
      surfaceContainerHighest: const Color(0xFF283247),
      outline: const Color(0xFF3B4762),
      outlineVariant: const Color(0xFF273045),
      error: const Color(0xFFEF4444),
      onError: Colors.white,
    );

    return _buildTheme(colorScheme, AppSemanticColors.dark);
  }

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    AppSemanticColors semantic,
  ) {
    final isDark = colorScheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: [semantic],
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 0.8,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant, width: 0.9),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        indicatorColor:
            colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.14),
        indicatorShape: const StadiumBorder(),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 21,
            color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          disabledBackgroundColor: colorScheme.surfaceContainerHighest,
          disabledForegroundColor:
              colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
          elevation: 0,
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          visualDensity: VisualDensity.compact,
          side: BorderSide(color: colorScheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          visualDensity: VisualDensity.compact,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: TextStyle(color: colorScheme.onSurface, fontSize: 12),
        side: BorderSide(color: colorScheme.outlineVariant),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? colorScheme.surfaceContainerHighest : colorScheme.onSurface,
        contentTextStyle: TextStyle(
          color: isDark ? colorScheme.onSurface : colorScheme.surface,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// Crisp Google Play-inspired Material 3 card surface with hairline border.
  static BoxDecoration surfaceCard(
    BuildContext context, {
    double radius = 16,
    Color? borderColor,
    Color? backgroundColor,
  }) {
    final cs = context.colorScheme;
    final app = context.appColors;
    return BoxDecoration(
      color: backgroundColor ?? cs.surfaceContainer,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ?? cs.outlineVariant,
        width: 0.9,
      ),
      boxShadow: [
        BoxShadow(
          color: app.cardShadow,
          blurRadius: 5,
          offset: const Offset(0, 1.5),
        ),
      ],
    );
  }
}
