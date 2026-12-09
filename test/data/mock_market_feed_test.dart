import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_universe.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/domain/market/market_feed.dart';
import 'package:trading_app/domain/market/stock_quote.dart';

void main() {
  group('MockMarketFeed', () {
    test('initializes all 10 required NSE stocks as single source', () {
      final feed = MockMarketFeed(autoStart: false, random: Random(1));
      addTearDown(feed.dispose);

      expect(StockUniverse.symbols.length, 10);
      for (final symbol in StockUniverse.symbols) {
        final quote = feed.currentQuote(symbol);
        expect(quote.symbol, symbol);
        expect(quote.lastPrice.isPositive, isTrue);
      }

      // Same ValueListenable shared across subscribers
      final listenerA = feed.watchSymbol('RELIANCE');
      final listenerB = feed.watchSymbol('RELIANCE');
      expect(identical(listenerA, listenerB), isTrue);

      feed.debugEmitTick('RELIANCE', Money.parse('1350.00'));
      expect(listenerA.value.lastPrice, Money.parse('1350.00'));
      expect(listenerB.value.lastPrice, Money.parse('1350.00'));
    });

    test('tracks tick direction, sequence, and listener cleanup', () {
      final feed = MockMarketFeed(
        autoStart: false,
        applyInitialSpread: false,
      );
      addTearDown(feed.dispose);

      final notifier = feed.watchSymbol('TCS');
      void listener() {}

      expect(feed.activeListenerCount('TCS'), 0);
      notifier.addListener(listener);
      expect(feed.activeListenerCount('TCS'), 1);

      final startPrice = notifier.value.lastPrice;
      feed.debugEmitTick('TCS', startPrice + Money.parse('10.00'));
      expect(notifier.value.direction, TickDirection.up);
      expect(notifier.value.tickSequence, 1);

      feed.debugEmitTick('TCS', startPrice - Money.parse('5.00'));
      expect(notifier.value.direction, TickDirection.down);
      expect(notifier.value.tickSequence, 2);

      notifier.removeListener(listener);
      expect(feed.activeListenerCount('TCS'), 0);
    });

    test('emits ticks at configurable stress rate (60+ ticks/sec)', () async {
      final feed = MockMarketFeed(
        initialConfig: const FeedConfig(ticksPerSecond: 80),
        random: Random(42),
      );
      addTearDown(feed.dispose);

      var received = 0;
      final sub = feed.ticks.listen((_) => received++);
      addTearDown(sub.cancel);

      await Future<void>.delayed(const Duration(milliseconds: 350));
      // At 80 ticks/sec over 350ms we expect ~28 ticks (>= 15 even on slow CI).
      expect(received, greaterThanOrEqualTo(15));
    });
  });
}
