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

  static const dark = TradingPalette(
    canvas: Color(0xFF0B0F14),
    surface: Color(0xFF121821),
    elevatedSurface: Color(0xFF19222E),
    border: Color(0xFF232E3E),
    textPrimary: Color(0xFFF3F6FA),
    textSecondary: Color(0xFF8B98AB),
    gain: Color(0xFF10B981),
    loss: Color(0xFFEF4444),
    accent: Color(0xFF3B82F6),
  );

  static const light = TradingPalette(
    canvas: Color(0xFFF4F6FA),
    surface: Color(0xFFFFFFFF),
    elevatedSurface: Color(0xFFEDF2F7),
    border: Color(0xFFDDE3EC),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF64748B),
    gain: Color(0xFF059669),
    loss: Color(0xFFDC2626),
    accent: Color(0xFF2563EB),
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
    );
  }
}

extension TradingThemeX on BuildContext {
  TradingPalette get palette =>
      Theme.of(this).extension<TradingPalette>() ?? TradingPalette.dark;
}

abstract final class AppTheme {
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
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.border),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        indicatorColor: palette.accent.withValues(alpha: 0.16),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? palette.accent : palette.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? palette.accent : palette.textSecondary,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.elevatedSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.accent, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.loss, width: 1.3),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.loss, width: 1.5),
        ),
      ),
    );
  }
}
