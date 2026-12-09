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

class PreferencesState extends Equatable {
  const PreferencesState({
    this.themeMode = ThemeMode.dark,
    this.language = AppLanguage.english,
  });

  final ThemeMode themeMode;
  final AppLanguage language;

  Locale get locale => language.locale;

  PreferencesState copyWith({
    ThemeMode? themeMode,
    AppLanguage? language,
  }) {
    return PreferencesState(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
    );
  }

  @override
  List<Object?> get props => [themeMode, language];
}
