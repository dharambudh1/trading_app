import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

enum AppLanguage {
  english('en'),
  hindi('hi');

  const AppLanguage(this.code);
  final String code;

  // Returns the Flutter Locale corresponding to this language option.
  Locale get locale => Locale(code);

  // Resolves an AppLanguage from its persisted string code.
  static AppLanguage fromCode(String? code) {
    for (final lang in AppLanguage.values) {
      if (lang.code == code) return lang;
    }
    return AppLanguage.english;
  }
}

/// Visual treatment applied to live price ticks to balance readability and
/// eye comfort under high-frequency updates.
enum TickFlashStyle {
  trailing('trailing'),
  softFade('soft_fade'),
  off('off');

  const TickFlashStyle(this.code);
  final String code;

  // Resolves a TickFlashStyle from its persisted string code.
  static TickFlashStyle fromCode(String? code) {
    for (final style in TickFlashStyle.values) {
      if (style.code == code) return style;
    }
    return TickFlashStyle.trailing;
  }
}

class PreferencesState extends Equatable {
  const PreferencesState({
    this.themeMode = ThemeMode.system,
    this.language = AppLanguage.english,
    this.tickFlashStyle = TickFlashStyle.trailing,
    this.odometerEnabled = true,
  });

  final ThemeMode themeMode;
  final AppLanguage language;
  final TickFlashStyle tickFlashStyle;
  final bool odometerEnabled;

  // Convenience getter exposing the active Locale.
  Locale get locale => language.locale;

  // Returns a copy of PreferencesState with the provided fields updated.
  PreferencesState copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
    TickFlashStyle? tickFlashStyle,
    bool? odometerEnabled,
  }) {
    return PreferencesState(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      tickFlashStyle: tickFlashStyle ?? this.tickFlashStyle,
      odometerEnabled: odometerEnabled ?? this.odometerEnabled,
    );
  }

  // Returns Equatable value properties for state comparison.
  @override
  List<Object?> get props => [
    themeMode,
    language,
    tickFlashStyle,
    odometerEnabled,
  ];
}
