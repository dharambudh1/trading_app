import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

enum AppLanguage {
  english('en'),
  hindi('hi');

  const AppLanguage(this.code);
  final String code;

  Locale get locale => Locale(code);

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

  static TickFlashStyle fromCode(String? code) {
    for (final style in TickFlashStyle.values) {
      if (style.code == code) return style;
    }
    return TickFlashStyle.trailing;
  }
}

class PreferencesState extends Equatable {
  const PreferencesState({
    this.themeMode = ThemeMode.dark,
    this.language = AppLanguage.english,
    this.tickFlashStyle = TickFlashStyle.trailing,
    this.odometerEnabled = true,
  });

  final ThemeMode themeMode;
  final AppLanguage language;
  final TickFlashStyle tickFlashStyle;
  final bool odometerEnabled;

  Locale get locale => language.locale;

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

  @override
  List<Object?> get props => [
        themeMode,
        language,
        tickFlashStyle,
        odometerEnabled,
      ];
}
