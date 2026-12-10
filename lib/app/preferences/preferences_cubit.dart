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
    final tickFlashStyle = TickFlashStyle.fromCode(
      store.getString(StorageKeys.tickFlashStyle),
    );
    final rawOdometer = store.getString(StorageKeys.odometerEnabled);
    final odometerEnabled = rawOdometer != 'false';

    return PreferencesState(
      themeMode: themeMode,
      language: language,
      tickFlashStyle: tickFlashStyle,
      odometerEnabled: odometerEnabled,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (isClosed || state.themeMode == mode) return;
    emit(state.copyWith(themeMode: mode));
    try {
      await _store.setString(StorageKeys.themeMode, mode.name);
    } catch (_) {}
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (isClosed || state.language == language) return;
    emit(state.copyWith(language: language));
    try {
      await _store.setString(StorageKeys.localeCode, language.code);
    } catch (_) {}
  }

  Future<void> setTickFlashStyle(TickFlashStyle style) async {
    if (isClosed || state.tickFlashStyle == style) return;
    emit(state.copyWith(tickFlashStyle: style));
    try {
      await _store.setString(StorageKeys.tickFlashStyle, style.code);
    } catch (_) {}
  }

  Future<void> setOdometerEnabled(bool enabled) async {
    if (isClosed || state.odometerEnabled == enabled) return;
    emit(state.copyWith(odometerEnabled: enabled));
    try {
      await _store.setString(
        StorageKeys.odometerEnabled,
        enabled ? 'true' : 'false',
      );
    } catch (_) {}
  }
}
