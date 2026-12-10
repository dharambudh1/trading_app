import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/preferences/preferences_cubit.dart';
import '../../app/preferences/preferences_state.dart';
import '../../app/theme/app_theme.dart';
import '../../domain/market/stock_quote.dart';
import '../constants/stock_universe.dart';
import '../l10n/l10n_extensions.dart';
import '../money/money.dart';
import '../navigation/safe_navigation.dart';
import 'app_bottom_sheet_surface.dart';
import 'app_icon.dart';
import 'price_flash_badge.dart';
import 'sliding_segment_control.dart';

/// Quiet AppBar button opening the Settings modal bottom sheet.
class PreferencesButton extends StatelessWidget {
  const PreferencesButton({super.key});

  @override
  // Renders the HugeIcons settings trigger cleanly in the AppBar.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return IconButton(
      key: const ValueKey('preferences_button'),
      tooltip: context.l10n.preferencesTooltip,
      // Opens the reactive Settings bottom sheet on tap.
      onPressed: () => PreferencesSheet.show(context),
      icon: AppIcon(
        HugeIcons.strokeRoundedSettings02,
        size: 20,
        color: palette.textSecondary,
      ),
    );
  }
}

/// Modal sheet exposing Theme, Price Highlight (with live demo), Odometer, and Language.
class PreferencesSheet extends StatelessWidget {
  const PreferencesSheet({super.key});

  /// Presents PreferencesSheet safely with shared PreferencesCubit access.
  static Future<void> show(BuildContext context) {
    return SafeNav.showSheet<void>(
      context: context,
      // Provides the active PreferencesCubit into the detached sheet tree.
      builder: (_) => BlocProvider.value(
        value: context.read<PreferencesCubit>(),
        child: const PreferencesSheet(),
      ),
    );
  }

  @override
  // Builds the scrollable settings content inside a theme-reactive sheet surface.
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AppBottomSheetSurface(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: BlocBuilder<PreferencesCubit, PreferencesState>(
          // Rebuilds controls cleanly whenever any user preference updates.
          builder: (context, state) {
            final cubit = context.read<PreferencesCubit>();
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.preferencesTitle,
                  style: AppTheme.displayStyle(
                    context,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.themeLabel,
                  style: AppTheme.eyebrowStyle(context, fontSize: 11),
                ),
                const SizedBox(height: 8),
                SlidingSegmentControl<ThemeMode>(
                  selectedValue: state.themeMode,
                  onChanged: cubit.setThemeMode,
                  options: [
                    SegmentOption(
                      value: ThemeMode.system,
                      label: l10n.themeSystem,
                      icon: HugeIcons.strokeRoundedComputer,
                      buttonKey: const ValueKey('theme_system_option'),
                    ),
                    SegmentOption(
                      value: ThemeMode.dark,
                      label: l10n.themeDark,
                      icon: HugeIcons.strokeRoundedMoon02,
                      buttonKey: const ValueKey('theme_dark_option'),
                    ),
                    SegmentOption(
                      value: ThemeMode.light,
                      label: l10n.themeLight,
                      icon: HugeIcons.strokeRoundedSun03,
                      buttonKey: const ValueKey('theme_light_option'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.tickFlashLabel,
                  style: AppTheme.eyebrowStyle(context, fontSize: 11),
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
                const SizedBox(height: 10),
                _PriceFlashPreview(
                  style: state.tickFlashStyle,
                  odometerEnabled: state.odometerEnabled,
                ),
                const SizedBox(height: 14),
                _OdometerToggleRow(
                  enabled: state.odometerEnabled,
                  onChanged: cubit.setOdometerEnabled,
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.languageLabel,
                  style: AppTheme.eyebrowStyle(context, fontSize: 11),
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

/// Compact toggle row enabling or disabling smooth vertical digit rolling.
class _OdometerToggleRow extends StatelessWidget {
  const _OdometerToggleRow({required this.enabled, required this.onChanged});

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  // Renders the clickable label block alongside an adaptive monochrome switch.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      // Toggles rolling digits when user taps anywhere on the row.
      onTap: () => onChanged(!enabled),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: palette.subtleFill,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.odometerLabel,
                    style: AppTheme.tickerStyle(
                      context,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    l10n.odometerSubtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Switch.adaptive(
              key: const ValueKey('odometer_toggle_switch'),
              value: enabled,
              activeTrackColor: palette.gain,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

/// Self-contained preview card inside PreferencesSheet showing live highlight styles.
class _PriceFlashPreview extends StatefulWidget {
  const _PriceFlashPreview({
    required this.style,
    required this.odometerEnabled,
  });

  final TickFlashStyle style;
  final bool odometerEnabled;

  @override
  // Creates mutable state managing the sample preview timer and quote notifier.
  State<_PriceFlashPreview> createState() => _PriceFlashPreviewState();
}

class _PriceFlashPreviewState extends State<_PriceFlashPreview> {
  static final _sampleStock = StockUniverse.all.first;
  static const List<int> _sequencePrices = [129440, 129515, 129470, 129610];

  late final ValueNotifier<StockQuote> _previewQuote;
  Timer? _timer;
  int _step = 0;

  @override
  // Initializes the sample quote stream and starts a gentle periodic tick timer.
  void initState() {
    super.initState();
    _previewQuote = ValueNotifier<StockQuote>(
      StockQuote(
        symbol: _sampleStock.symbol,
        lastPrice: Money.fromPaise(_sequencePrices.first),
        previousClose: _sampleStock.startingPrice,
        previousTickPrice: _sampleStock.startingPrice,
        tickSequence: 0,
        direction: TickDirection.up,
        updatedAt: DateTime.now(),
      ),
    );
    _timer = Timer.periodic(
      const Duration(milliseconds: 1800),
      // Advances the preview quote on each periodic tick.
      (_) => _emitNextTick(),
    );
  }

  @override
  // Plays one sample tick immediately whenever the user toggles preview settings.
  void didUpdateWidget(covariant _PriceFlashPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.style != widget.style ||
        oldWidget.odometerEnabled != widget.odometerEnabled) {
      // Triggers post-frame so theme updates have propagated before flashing.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _emitNextTick();
        }
      });
    }
  }

  // Advances the demo quote to the next price step in the alternating sequence.
  void _emitNextTick() {
    if (!mounted) return;
    final prev = _previewQuote.value;
    _step = (_step + 1) % _sequencePrices.length;
    final nextPrice = Money.fromPaise(_sequencePrices[_step]);
    final dir = nextPrice >= prev.lastPrice
        ? TickDirection.up
        : TickDirection.down;

    _previewQuote.value = StockQuote(
      symbol: prev.symbol,
      lastPrice: nextPrice,
      previousClose: prev.previousClose,
      previousTickPrice: prev.lastPrice,
      tickSequence: prev.tickSequence + 1,
      direction: dir,
      updatedAt: DateTime.now(),
    );
  }

  @override
  // Cancels the timer and disposes the preview notifier cleanly on exit.
  void dispose() {
    _timer?.cancel();
    _previewQuote.dispose();
    super.dispose();
  }

  @override
  // Builds the preview tile displaying a sample ticker and PriceFlashBadge.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: palette.canvas,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.divider, width: 0.7),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _sampleStock.symbol,
                  style: AppTheme.tickerStyle(context, fontSize: 13.5),
                ),
                Text(
                  l10n.tickFlashPreviewLabel,
                  style: TextStyle(fontSize: 11, color: palette.textSecondary),
                ),
              ],
            ),
          ),
          PriceFlashBadge(
            key: const ValueKey('flash_preview_badge'),
            quoteListenable: _previewQuote,
            priceFontSize: 14.5,
          ),
        ],
      ),
    );
  }
}
