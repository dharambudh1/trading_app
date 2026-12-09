import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/storage/key_value_store.dart';
import '../../core/storage/storage_keys.dart';
import 'preferences_state.dart';

/// Persists and broadcasts user theme mode and locale preferences.
class PreferencesCubit extends Cubit<PreferencesState> {
  PreferencesCubit({required this._store}) : super(_loadInitial(_store));

  final KeyValueStore _store;

  static PreferencesState _loadInitial(KeyValueStore store) {
    final rawTheme = store.getString(StorageKeys.themeMode);
    final themeMode = switch (rawTheme) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };

    final language = AppLanguage.fromCode(
      store.getString(StorageKeys.localeCode),
    );

    return PreferencesState(
      themeMode: themeMode,
      language: language,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state.themeMode == mode) return;
    emit(state.copyWith(themeMode: mode));
    await _store.setString(StorageKeys.themeMode, mode.name);
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (state.language == language) return;
    emit(state.copyWith(language: language));
    await _store.setString(StorageKeys.localeCode, language.code);
  }
}
