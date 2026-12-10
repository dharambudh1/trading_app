import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/preferences/preferences_cubit.dart';
import 'package:trading_app/app/preferences/preferences_state.dart';
import 'package:trading_app/core/storage/key_value_store.dart';

void main() {
  group('PreferencesCubit', () {
    test('defaults to Auto theme, Digits highlight, Rolling Numbers ON, and English, and persists changes across restarts', () async {
      final store = MemoryKeyValueStore();
      var cubit = PreferencesCubit(store: store);

      expect(cubit.state.themeMode, ThemeMode.system);
      expect(cubit.state.language, AppLanguage.english);
      expect(cubit.state.tickFlashStyle, TickFlashStyle.trailing);
      expect(cubit.state.odometerEnabled, isTrue);
      expect(cubit.state.locale, const Locale('en'));

      await cubit.setThemeMode(ThemeMode.dark);
      await cubit.setLanguage(AppLanguage.hindi);
      await cubit.setTickFlashStyle(TickFlashStyle.softFade);
      await cubit.setOdometerEnabled(false);
      await cubit.close();

      // Restart with new cubit over same store
      cubit = PreferencesCubit(store: store);
      addTearDown(cubit.close);

      expect(cubit.state.themeMode, ThemeMode.dark);
      expect(cubit.state.language, AppLanguage.hindi);
      expect(cubit.state.tickFlashStyle, TickFlashStyle.softFade);
      expect(cubit.state.odometerEnabled, isFalse);
      expect(cubit.state.locale, const Locale('hi'));

      await cubit.setThemeMode(ThemeMode.light);
      expect(cubit.state.themeMode, ThemeMode.light);
      await cubit.setThemeMode(ThemeMode.system);
      expect(cubit.state.themeMode, ThemeMode.system);
      await cubit.setTickFlashStyle(TickFlashStyle.off);
      expect(cubit.state.tickFlashStyle, TickFlashStyle.off);
      await cubit.setOdometerEnabled(true);
      expect(cubit.state.odometerEnabled, isTrue);
    });
  });
}
