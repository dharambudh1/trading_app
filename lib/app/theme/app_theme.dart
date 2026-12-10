import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../preferences/preferences_state.dart';

/// Platform-adaptive scroll physics supporting smooth Apple bounce and Android stretch.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  // Uses crisp Apple bouncing scroll physics on iOS/macOS and stretch on Android.
  ScrollPhysics getScrollPhysics(BuildContext context) {
    final platform = getPlatform(context);
    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      return const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      );
    }
    return super.getScrollPhysics(context);
  }
}

/// Restrained monochrome financial palette with eye-comfortable gain/loss tones.
class TradingPalette extends ThemeExtension<TradingPalette> {
  const TradingPalette({
    required this.canvas,
    required this.surface,
    required this.subtleFill,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.gain,
    required this.loss,
    required this.accent,
    required this.navBackground,
    required this.onAccent,
    this.tickFlashStyle = TickFlashStyle.trailing,
    this.odometerEnabled = true,
  });

  final Color canvas;
  final Color surface;
  final Color subtleFill;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color gain;
  final Color loss;
  final Color accent;
  final Color navBackground;
  final Color onAccent;
  final TickFlashStyle tickFlashStyle;
  final bool odometerEnabled;

  static const dark = TradingPalette(
    canvas: Color(0xFF0A0B0E),
    surface: Color(0xFF13151A),
    subtleFill: Color(0xFF1C1F27),
    divider: Color(0x14FFFFFF), // 8% white hairline
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFF8B909E),
    gain: Color(0xFF22AB94), // TradingView-inspired calm teal-emerald
    loss: Color(0xFFEF5350), // TradingView-inspired warm coral-red
    accent: Color(0xFFF3F4F6),
    navBackground: Color(0xE615171E),
    onAccent: Color(0xFF0A0B0E),
  );

  static const light = TradingPalette(
    canvas: Color(0xFFFFFFFF),
    surface: Color(0xFFF7F8FA),
    subtleFill: Color(0xFFECEEF2),
    divider: Color(0x12000000), // 7% black hairline
    textPrimary: Color(0xFF0F1115),
    textSecondary: Color(0xFF6B7280),
    gain: Color(0xFF088770),
    loss: Color(0xFFD93842),
    accent: Color(0xFF0F1115),
    navBackground: Color(0xEEFFFFFF),
    onAccent: Color(0xFFFFFFFF),
  );

  // Maps a numeric delta to gain, loss, or neutral secondary text color.
  Color pnlColor(int value) {
    if (value > 0) return gain;
    if (value < 0) return loss;
    return textSecondary;
  }

  // Returns a copy of TradingPalette with overridden colors or motion flags.
  @override
  TradingPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? subtleFill,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? gain,
    Color? loss,
    Color? accent,
    Color? navBackground,
    Color? onAccent,
    TickFlashStyle? tickFlashStyle,
    bool? odometerEnabled,
  }) {
    return TradingPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      subtleFill: subtleFill ?? this.subtleFill,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      gain: gain ?? this.gain,
      loss: loss ?? this.loss,
      accent: accent ?? this.accent,
      navBackground: navBackground ?? this.navBackground,
      onAccent: onAccent ?? this.onAccent,
      tickFlashStyle: tickFlashStyle ?? this.tickFlashStyle,
      odometerEnabled: odometerEnabled ?? this.odometerEnabled,
    );
  }

  // Linearly interpolates palette colors during smooth theme transitions.
  @override
  TradingPalette lerp(
    covariant ThemeExtension<TradingPalette>? other,
    double t,
  ) {
    if (other is! TradingPalette) return this;
    return TradingPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      subtleFill: Color.lerp(subtleFill, other.subtleFill, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      gain: Color.lerp(gain, other.gain, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      navBackground: Color.lerp(navBackground, other.navBackground, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      tickFlashStyle: t == 0 ? tickFlashStyle : other.tickFlashStyle,
      odometerEnabled: t == 0 ? odometerEnabled : other.odometerEnabled,
    );
  }
}

extension TradingThemeX on BuildContext {
  // Returns the active TradingPalette extension or falls back to dark theme.
  TradingPalette get palette =>
      Theme.of(this).extension<TradingPalette>() ?? TradingPalette.dark;
}

abstract final class AppTheme {
  static const double floatingNavClearance = 96;

  /// Multi-font editorial stack inspired by ionio.ai:
  /// - PlayfairDisplay: Editorial screen titles, dialog headers & display moments
  /// - SpaceGrotesk: Tickers, navigation tabs, hero currency figures & CTAs
  /// - JetBrainsMono: Technical eyebrows, live counters, IDs & tabular market prices
  /// - Inter: Clean UI body, company names & form labels
  static const String uiFont = 'Inter';
  static const String displayFont = 'PlayfairDisplay';
  static const String tickerFont = 'SpaceGrotesk';
  static const String monoFont = 'JetBrainsMono';
  static const List<String> monoFallback = [uiFont];

  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  // Returns Playfair Display editorial style for screen titles and dialogs.
  static TextStyle displayStyle(
    BuildContext context, {
    double fontSize = 22,
    FontWeight fontWeight = FontWeight.w600,
    FontStyle fontStyle = FontStyle.normal,
    double letterSpacing = -0.4,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: displayFont,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      color: color ?? context.palette.textPrimary,
    );
  }

  // Returns Space Grotesk geometric style for ticker symbols, tabs, and buttons.
  static TextStyle tickerStyle(
    BuildContext context, {
    double fontSize = 15.5,
    FontWeight fontWeight = FontWeight.w700,
    double letterSpacing = -0.3,
    Color? color,
    bool tabular = false,
  }) {
    return TextStyle(
      fontFamily: tickerFont,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color ?? context.palette.textPrimary,
      fontFeatures: tabular ? tabularFeatures : null,
    );
  }

  // Returns tracked uppercase JetBrains Mono style for section labels.
  static TextStyle eyebrowStyle(
    BuildContext context, {
    double fontSize = 11,
    FontWeight fontWeight = FontWeight.w600,
    double letterSpacing = 0.85,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: monoFont,
      fontFamilyFallback: monoFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color ?? context.palette.textSecondary,
    );
  }

  // Returns tabular JetBrains Mono style for timestamps, order IDs, and badges.
  static TextStyle monoStyle(
    BuildContext context, {
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    double? letterSpacing,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: monoFont,
      fontFamilyFallback: monoFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color ?? context.palette.textPrimary,
      fontFeatures: tabularFeatures,
    );
  }

  // Returns tabular JetBrains Mono style for live prices and rupee metrics.
  static TextStyle numericStyle(
    BuildContext context, {
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: monoFont,
      fontFamilyFallback: monoFallback,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? context.palette.textPrimary,
      fontFeatures: tabularFeatures,
    );
  }

  // Builds dark ThemeData configured with the requested ticker preferences.
  static ThemeData dark({
    TickFlashStyle tickFlashStyle = TickFlashStyle.trailing,
    bool odometerEnabled = true,
  }) => _build(
    Brightness.dark,
    TradingPalette.dark.copyWith(
      tickFlashStyle: tickFlashStyle,
      odometerEnabled: odometerEnabled,
    ),
  );

  // Builds light ThemeData configured with the requested ticker preferences.
  static ThemeData light({
    TickFlashStyle tickFlashStyle = TickFlashStyle.trailing,
    bool odometerEnabled = true,
  }) => _build(
    Brightness.light,
    TradingPalette.light.copyWith(
      tickFlashStyle: tickFlashStyle,
      odometerEnabled: odometerEnabled,
    ),
  );

  // Assembles shared Material 3 theme rules, component shapes, and typography.
  static ThemeData _build(Brightness brightness, TradingPalette palette) {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: uiFont,
      brightness: brightness,
      scaffoldBackgroundColor: palette.canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2563EB),
        brightness: brightness,
        surface: palette.surface,
        primary: palette.accent,
        onPrimary: palette.onAccent,
      ),
      extensions: [palette],
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: uiFont),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.canvas,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 18,
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          fontFamily: displayFont,
          color: palette.textPrimary,
          fontSize: 25,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.divider, width: 0.7),
        ),
        titleTextStyle: TextStyle(
          fontFamily: displayFont,
          color: palette.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.surface,
        contentTextStyle: TextStyle(
          fontFamily: uiFont,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: palette.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.divider, width: 0.7),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: palette.textSecondary.withValues(alpha: 0.35),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.divider, width: 0.7),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.divider,
        thickness: 0.7,
        space: 0.7,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          side: BorderSide(color: palette.divider, width: 1),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.textPrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.subtleFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: palette.textSecondary.withValues(alpha: 0.45),
            width: 1,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.loss, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.loss, width: 1.2),
        ),
      ),
    );
  }
}
