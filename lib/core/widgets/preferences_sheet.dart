import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/preferences/preferences_cubit.dart';
import '../../app/preferences/preferences_state.dart';
import '../../app/theme/app_theme.dart';
import '../l10n/l10n_extensions.dart';
import 'sliding_segment_control.dart';

/// Quiet AppBar button opening Theme & Language preferences.
class PreferencesButton extends StatelessWidget {
  const PreferencesButton({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return IconButton(
      key: const ValueKey('preferences_button'),
      tooltip: context.l10n.preferencesTooltip,
      onPressed: () => PreferencesSheet.show(context),
      icon: Icon(
        Icons.settings_outlined,
        size: 21,
        color: palette.textSecondary,
      ),
    );
  }
}

/// Modal sheet exposing Theme Mode (System / Dark / Light) and Language switchers.
class PreferencesSheet extends StatelessWidget {
  const PreferencesSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<PreferencesCubit>(),
        child: const PreferencesSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: BlocBuilder<PreferencesCubit, PreferencesState>(
          builder: (context, state) {
            final cubit = context.read<PreferencesCubit>();
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.preferencesTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.themeLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SlidingSegmentControl<ThemeMode>(
                  selectedValue: state.themeMode,
                  onChanged: cubit.setThemeMode,
                  options: [
                    SegmentOption(
                      value: ThemeMode.system,
                      label: l10n.themeSystem,
                      icon: Icons.brightness_auto_outlined,
                      buttonKey: const ValueKey('theme_system_option'),
                    ),
                    SegmentOption(
                      value: ThemeMode.dark,
                      label: l10n.themeDark,
                      icon: Icons.dark_mode_outlined,
                      buttonKey: const ValueKey('theme_dark_option'),
                    ),
                    SegmentOption(
                      value: ThemeMode.light,
                      label: l10n.themeLight,
                      icon: Icons.light_mode_outlined,
                      buttonKey: const ValueKey('theme_light_option'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.tickFlashLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SlidingSegmentControl<TickFlashStyle>(
                  selectedValue: state.tickFlashStyle,
                  onChanged: cubit.setTickFlashStyle,
                  options: [
                    SegmentOption(
                      value: TickFlashStyle.trailing,
                      label: l10n.tickFlashTrailing,
                      buttonKey: const ValueKey('flash_trailing_option'),
                    ),
                    SegmentOption(
                      value: TickFlashStyle.softFade,
                      label: l10n.tickFlashSoftFade,
                      buttonKey: const ValueKey('flash_soft_fade_option'),
                    ),
                    SegmentOption(
                      value: TickFlashStyle.off,
                      label: l10n.tickFlashOff,
                      buttonKey: const ValueKey('flash_off_option'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.languageLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SlidingSegmentControl<AppLanguage>(
                  selectedValue: state.language,
                  onChanged: cubit.setLanguage,
                  options: [
                    SegmentOption(
                      value: AppLanguage.english,
                      label: l10n.languageEnglish,
                      buttonKey: const ValueKey('lang_en_option'),
                    ),
                    SegmentOption(
                      value: AppLanguage.hindi,
                      label: l10n.languageHindi,
                      buttonKey: const ValueKey('lang_hi_option'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
