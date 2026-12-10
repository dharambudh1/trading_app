import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/preferences/preferences_state.dart';
import 'package:trading_app/app/theme/app_theme.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/widgets/price_flash_badge.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';

void main() {
  group('PriceFlashBadge TradingView-style tick transitions', () {
    test('computeChangedTailStart anchors prefix and groups decimals', () {
      // Single-paise move keeps full two-digit decimal tail together
      final dec = computeChangedTailStart('₹1,293.40', '₹1,293.45');
      expect('₹1,293.45'.substring(0, dec), '₹1,293.');
      expect('₹1,293.45'.substring(dec), '45');

      // Integer transition highlights changed integer+decimal tail
      final intRoll = computeChangedTailStart('₹1,293.95', '₹1,294.00');
      expect('₹1,294.00'.substring(0, intRoll), '₹1,29');
      expect('₹1,294.00'.substring(intRoll), '4.00');

      // Currency symbol stays anchored even on length change
      final lenRoll = computeChangedTailStart('₹999.95', '₹1,000.00');
      expect('₹1,000.00'.substring(0, lenRoll), '₹');
      expect('₹1,000.00'.substring(lenRoll), '1,000.00');
    });

    testWidgets(
      'trailing mode renders partial tail highlight with zero horizontal layout jump',
      (tester) async {
        final feed = MockMarketFeed(
          autoStart: false,
          applyInitialSpread: false,
        );
        addTearDown(feed.dispose);

        // Start on an existing positive tick so day-change signs ('+') are already
        // present and digit count stays constant across subsequent ticks.
        feed.debugEmitTick('RELIANCE', Money.parse('1285.55'));

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(tickFlashStyle: TickFlashStyle.trailing),
            home: Scaffold(
              body: Align(
                alignment: Alignment.centerRight,
                child: PriceFlashBadge(
                  quoteListenable: feed.watchSymbol('RELIANCE'),
                ),
              ),
            ),
          ),
        );

        final initialX = tester.getTopRight(find.text('₹1,285.55')).dx;

        feed.debugEmitTick('RELIANCE', Money.parse('1285.95'));
        await tester.pump();

        expect(find.text('₹1,285.95'), findsOneWidget);
        expect(find.byKey(const ValueKey('tick_flash_up')), findsOneWidget);

        final activeX = tester.getTopRight(find.text('₹1,285.95')).dx;
        expect(activeX, closeTo(initialX, 0.5));

        await tester.pump(const Duration(milliseconds: 750));
        expect(find.byKey(const ValueKey('tick_flash_up')), findsNothing);
        final settledX = tester.getTopRight(find.text('₹1,285.95')).dx;
        expect(settledX, closeTo(initialX, 0.5));
      },
    );

    testWidgets(
      'off mode updates prices silently without directional flash cues',
      (tester) async {
        final feed = MockMarketFeed(
          autoStart: false,
          applyInitialSpread: false,
        );
        addTearDown(feed.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(tickFlashStyle: TickFlashStyle.off),
            home: Scaffold(
              body: Center(
                child: PriceFlashBadge(
                  quoteListenable: feed.watchSymbol('TCS'),
                ),
              ),
            ),
          ),
        );

        feed.debugEmitTick('TCS', Money.parse('4100.00'));
        await tester.pump();

        expect(find.text('₹4,100.00'), findsOneWidget);
        expect(find.byKey(const ValueKey('tick_flash_up')), findsNothing);
        expect(find.byKey(const ValueKey('tick_flash_down')), findsNothing);
      },
    );
  });
}
