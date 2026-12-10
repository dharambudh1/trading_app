import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_universe.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/data/portfolio/local_portfolio_repository.dart';
import 'package:trading_app/domain/portfolio/order.dart';
import 'package:trading_app/features/holdings/cubit/holdings_cubit.dart';
import 'package:trading_app/features/holdings/cubit/holdings_state.dart';

void main() {
  group('HoldingsCubit sorting, rank-diffing, and summary invariant', () {
    late MemoryKeyValueStore store;
    late MockMarketFeed feed;
    late LocalPortfolioRepository repo;
    late HoldingsCubit cubit;

    setUp(() {
      store = MemoryKeyValueStore();
      feed = MockMarketFeed(autoStart: false, applyInitialSpread: false);
      repo = LocalPortfolioRepository(store: store, marketFeed: feed);
      cubit = HoldingsCubit(portfolioRepository: repo, marketFeed: feed);
    });

    tearDown(() async {
      await cubit.close();
      repo.dispose();
      feed.dispose();
    });

    test('defaults to P&L desc, reorders when P&L crosses, and avoids unnecessary list emits', () async {
      feed.debugEmitTick('RELIANCE', Money.parse('1000.00'));
      feed.debugEmitTick('INFY', Money.parse('1000.00'));
      await repo.placeMarketOrder(
        symbol: 'RELIANCE',
        side: OrderSide.buy,
        rawQuantity: '2',
      );
      await repo.placeMarketOrder(
        symbol: 'INFY',
        side: OrderSide.buy,
        rawQuantity: '2',
      );

      // Set RELIANCE P&L = +100, INFY P&L = -50 -> order [RELIANCE, INFY]
      feed.debugEmitTick('RELIANCE', Money.parse('1050.00'));
      feed.debugEmitTick('INFY', Money.parse('975.00'));
      await pumpEventQueue();
      expect(cubit.state.orderedSymbols, ['RELIANCE', 'INFY']);

      var stateEmissions = 0;
      final sub = cubit.stream.listen((_) => stateEmissions++);
      addTearDown(sub.cancel);

      // Small tick that changes RELIANCE P&L to +120 without changing rank -> 0 list emissions!
      feed.debugEmitTick('RELIANCE', Money.parse('1060.00'));
      await pumpEventQueue();
      expect(stateEmissions, 0);
      expect(cubit.summaryListenable.value.totalPnl, Money.parse('70.00'));

      // INFY surges from loss to gain (+200) -> crosses RELIANCE -> reorders!
      feed.debugEmitTick('INFY', Money.parse('1100.00'));
      await pumpEventQueue();
      expect(stateEmissions, 1);
      expect(cubit.state.orderedSymbols, ['INFY', 'RELIANCE']);

      // Sort by Symbol ascending
      cubit.setSort(HoldingSortField.symbol);
      expect(cubit.state.orderedSymbols, ['INFY', 'RELIANCE']);
      cubit.setSort(HoldingSortField.symbol); // toggle descending
      expect(cubit.state.orderedSymbols, ['RELIANCE', 'INFY']);
    });

    test(
      'aggregate summary equals exact sum of all 10 held rows at any moment',
      () async {
        for (final symbol in StockUniverse.symbols) {
          feed.debugEmitTick(symbol, Money.parse('500.05'));
          final res = await repo.placeMarketOrder(
            symbol: symbol,
            side: OrderSide.buy,
            rawQuantity: '3',
          );
          expect(res.isSuccess, isTrue);
        }

        // Tick all 10 stocks to varied decimal prices
        for (var i = 0; i < StockUniverse.symbols.length; i++) {
          final sym = StockUniverse.symbols[i];
          final delta = Money.fromPaise((i - 4) * 37); // varied paise up & down
          feed.debugEmitTick(sym, Money.parse('500.05') + delta);
        }
        await pumpEventQueue();

        final summary = cubit.summaryListenable.value;
        var sumInvested = Money.zero;
        var sumCurrent = Money.zero;
        var sumPnl = Money.zero;

        for (final holding in repo.currentSnapshot.holdings.values) {
          final ltp = feed.currentQuote(holding.symbol).lastPrice;
          sumInvested = sumInvested + holding.totalInvested;
          sumCurrent = sumCurrent + holding.currentValue(ltp);
          sumPnl = sumPnl + holding.pnl(ltp);
        }

        expect(summary.totalInvested, sumInvested);
        expect(summary.totalCurrentValue, sumCurrent);
        expect(summary.totalPnl, sumPnl);
        expect(summary.holdingCount, 10);
      },
    );
  });
}
