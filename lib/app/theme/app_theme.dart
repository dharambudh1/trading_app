import 'package:material_ui/material_ui.dart';

/// Semantic financial palette exposed through [ThemeData.extensions].
class TradingPalette extends ThemeExtension<TradingPalette> {
  const TradingPalette({
    required this.canvas,
    required this.surface,
    required this.elevatedSurface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.gain,
    required this.loss,
    required this.accent,
    required this.accentSecondary,
    required this.navBackground,
    required this.heroStart,
    required this.heroEnd,
  });

  final Color canvas;
  final Color surface;
  final Color elevatedSurface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color gain;
  final Color loss;
  final Color accent;
  final Color accentSecondary;
  final Color navBackground;
  final Color heroStart;
  final Color heroEnd;

  static const dark = TradingPalette(
    canvas: Color(0xFF070A0F),
    surface: Color(0xFF101621),
    elevatedSurface: Color(0xFF17202E),
    border: Color(0xFF233044),
    textPrimary: Color(0xFFF4F7FB),
    textSecondary: Color(0xFF8C9BB2),
    gain: Color(0xFF10B981),
    loss: Color(0xFFF43F5E),
    accent: Color(0xFF3B82F6),
    accentSecondary: Color(0xFF6366F1),
    navBackground: Color(0xD9121A27),
    heroStart: Color(0xFF131E31),
    heroEnd: Color(0xFF0E1522),
  );

  static const light = TradingPalette(
    canvas: Color(0xFFF2F5FA),
    surface: Color(0xFFFFFFFF),
    elevatedSurface: Color(0xFFEAF0F8),
    border: Color(0xFFD9E2EF),
    textPrimary: Color(0xFF0B1324),
    textSecondary: Color(0xFF5D6B82),
    gain: Color(0xFF059669),
    loss: Color(0xFFE11D48),
    accent: Color(0xFF2563EB),
    accentSecondary: Color(0xFF4F46E5),
    navBackground: Color(0xE8FFFFFF),
    heroStart: Color(0xFFFFFFFF),
    heroEnd: Color(0xFFEEF4FF),
  );

  Color pnlColor(int value) {
    if (value > 0) return gain;
    if (value < 0) return loss;
    return textSecondary;
  }

  @override
  TradingPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? elevatedSurface,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? gain,
    Color? loss,
    Color? accent,
    Color? accentSecondary,
    Color? navBackground,
    Color? heroStart,
    Color? heroEnd,
  }) {
    return TradingPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      gain: gain ?? this.gain,
      loss: loss ?? this.loss,
      accent: accent ?? this.accent,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      navBackground: navBackground ?? this.navBackground,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
    );
  }

  @override
  TradingPalette lerp(covariant ThemeExtension<TradingPalette>? other, double t) {
    if (other is! TradingPalette) return this;
    return TradingPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      gain: Color.lerp(gain, other.gain, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      navBackground: Color.lerp(navBackground, other.navBackground, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}

extension TradingThemeX on BuildContext {
  TradingPalette get palette =>
      Theme.of(this).extension<TradingPalette>() ?? TradingPalette.dark;
}

abstract final class AppTheme {
  /// Bottom scroll clearance so content comfortably clears the floating nav pill.
  static const double floatingNavClearance = 104;

  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle numericStyle(
    BuildContext context, {
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? context.palette.textPrimary,
      fontFeatures: tabularFeatures,
    );
  }

  static ThemeData dark() => _build(Brightness.dark, TradingPalette.dark);

  static ThemeData light() => _build(Brightness.light, TradingPalette.light);

  static ThemeData _build(Brightness brightness, TradingPalette palette) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: palette.canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.accent,
        brightness: brightness,
        surface: palette.surface,
      ),
      extensions: [palette],
    );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: palette.textPrimary,
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: palette.border),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border.withValues(alpha: 0.7),
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: palette.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.elevatedSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.loss, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.loss, width: 1.5),
        ),
      ),
    );
  }
}
