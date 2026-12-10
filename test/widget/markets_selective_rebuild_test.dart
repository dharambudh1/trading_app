import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/preferences/preferences_cubit.dart';
import 'package:trading_app/app/theme/app_theme.dart';
import 'package:trading_app/core/constants/stock_universe.dart';
import 'package:trading_app/core/l10n/l10n_extensions.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/domain/market/market_feed.dart';
import 'package:trading_app/features/markets/presentation/markets_screen.dart';
import 'package:trading_app/l10n/app_localizations.dart';

void main() {
  group(
    'MarketsScreen selective rebuilds, flash direction, and stress mode',
    () {
      testWidgets(
        'only affected cell rebuilds on tick and flash direction differs up vs down',
        (tester) async {
          final feed = MockMarketFeed(
            autoStart: false,
            applyInitialSpread: false,
          );
          addTearDown(feed.dispose);

          await tester.pumpWidget(
            BlocProvider(
              create: (_) => PreferencesCubit(store: MemoryKeyValueStore()),
              child: MaterialApp(
                theme: AppTheme.dark(),
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: MarketsScreen(marketFeed: feed, onOpenTicket: (_) {}),
              ),
            ),
          );

          // Track widget rebuilds after initial mount
          final rebuiltWidgets = <String>[];
          final previousHook = debugOnRebuildDirtyWidget;
          debugOnRebuildDirtyWidget = (Element element, bool builtOnce) {
            rebuiltWidgets.add(element.widget.runtimeType.toString());
          };
          addTearDown(() => debugOnRebuildDirtyWidget = previousHook);

          // Tick ONLY RELIANCE upward
          feed.debugEmitTick('RELIANCE', Money.parse('1305.50'));
          await tester.pump();

          // Confirm RELIANCE updated & shows calm upward flash indicator without layout jump
          expect(find.text('₹1,305.50'), findsOneWidget);
          expect(find.byKey(const ValueKey('tick_flash_up')), findsOneWidget);
          expect(find.byKey(const ValueKey('tick_flash_down')), findsNothing);

          // Only the single PriceFlashBadge subtree rebuilt, not MarketsScreen or ListView
          expect(rebuiltWidgets.contains('MarketsScreen'), isFalse);
          expect(rebuiltWidgets.contains('MarketStockTile'), isFalse);
          expect(
            rebuiltWidgets.where((name) => name == 'PriceFlashBadge').length,
            1,
          );

          // Wait partway (< cooldown) and emit another upward tick: price updates cleanly
          // in place without forcing a second bright strobe peak.
          await tester.pump(const Duration(milliseconds: 120));
          feed.debugEmitTick('RELIANCE', Money.parse('1306.10'));
          await tester.pump();
          expect(find.text('₹1,306.10'), findsOneWidget);

          // Let RELIANCE flash finish smoothly, then tick TCS downward
          await tester.pump(const Duration(milliseconds: 700));
          rebuiltWidgets.clear();

          feed.debugEmitTick('TCS', Money.parse('4080.00'));
          await tester.pump();
          expect(find.text('₹4,080.00'), findsOneWidget);
          expect(find.byKey(const ValueKey('tick_flash_down')), findsOneWidget);
          expect(find.byKey(const ValueKey('tick_flash_up')), findsNothing);
          expect(
            rebuiltWidgets.where((name) => name == 'PriceFlashBadge').length,
            1,
          );

          // Switch to Stress preset (60/s)
          await tester.tap(find.text('Stress (60/s)'));
          await tester.pump();
          expect(
            feed.config.ticksPerSecond,
            FeedSpeedPreset.stress.ticksPerSecond,
          );

          // Scroll list smoothly and verify last stock AXISBANK is reachable
          await tester.drag(find.byType(ListView), const Offset(0, -500));
          await tester.pump();
          expect(find.text(StockUniverse.symbols.last), findsOneWidget);
        },
      );

      testWidgets(
        'returning after navigating away immediately shows current live prices',
        (tester) async {
          final feed = MockMarketFeed(
            autoStart: false,
            applyInitialSpread: false,
          );
          addTearDown(feed.dispose);

          await tester.pumpWidget(
            BlocProvider(
              create: (_) => PreferencesCubit(store: MemoryKeyValueStore()),
              child: MaterialApp(
                theme: AppTheme.dark(),
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Builder(
                  builder: (context) => MarketsScreen(
                    marketFeed: feed,
                    onOpenTicket: (_) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const Scaffold(body: Text('Other Route')),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );

          // Navigate away to another route
          await tester.tap(find.text('RELIANCE'));
          await tester.pumpAndSettle();
          expect(find.text('Other Route'), findsOneWidget);

          // Feed continues ticking while user is away
          feed.debugEmitTick('RELIANCE', Money.parse('1499.95'));

          // Return to Markets
          Navigator.of(tester.element(find.text('Other Route'))).pop();
          await tester.pumpAndSettle();

          // Latest price is rendered immediately (not stale) and without bogus flash
          expect(find.text('₹1,499.95'), findsOneWidget);
        },
      );
    },
  );
}
