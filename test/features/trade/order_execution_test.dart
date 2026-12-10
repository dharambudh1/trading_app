import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trading_app/core/money/money.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/data/portfolio/local_portfolio_repository.dart';
import 'package:trading_app/domain/portfolio/order.dart';
import 'package:trading_app/domain/portfolio/order_validation.dart';
import 'package:trading_app/domain/portfolio/portfolio_snapshot.dart';

void main() {
  group('Order execution, decimal math, and persistence', () {
    late MemoryKeyValueStore store;
    late MockMarketFeed feed;
    late LocalPortfolioRepository repo;

    setUp(() {
      store = MemoryKeyValueStore();
      feed = MockMarketFeed(autoStart: false, applyInitialSpread: false);
      repo = LocalPortfolioRepository(store: store, marketFeed: feed);
    });

    tearDown(() {
      repo.dispose();
      feed.dispose();
    });

    test(
      'blocks fractional, negative, zero, and non-numeric quantities',
      () async {
        for (final invalid in ['', '0', '-5', '2.5', '10.0', 'abc']) {
          final result = await repo.placeMarketOrder(
            symbol: 'RELIANCE',
            side: OrderSide.buy,
            rawQuantity: invalid,
          );
          expect(
            result.isSuccess,
            isFalse,
            reason: 'Input "$invalid" must fail',
          );
        }
        expect(
          repo.currentSnapshot.walletBalance,
          PortfolioSnapshot.defaultInitialBalance,
        );
        expect(repo.currentSnapshot.orders, isEmpty);
      },
    );

    test(
      'executes Buy at submission-time LTP and updates avg cost across lots',
      () async {
        // Lot 1: 10 INFY @ ₹1,000.10 = ₹10,001.00
        feed.debugEmitTick('INFY', Money.parse('1000.10'));
        final buy1 = await repo.placeMarketOrder(
          symbol: 'INFY',
          side: OrderSide.buy,
          rawQuantity: '10',
        );
        expect(buy1.isSuccess, isTrue);
        expect(buy1.order!.orderValue, Money.parse('10001.00'));
        expect(
          repo.currentSnapshot.walletBalance,
          Money.parse('100000.00') - Money.parse('10001.00'),
        );

        // Tick changes before second Buy -> executes at latest LTP ₹1,002.20
        feed.debugEmitTick('INFY', Money.parse('1002.20'));
        final buy2 = await repo.placeMarketOrder(
          symbol: 'INFY',
          side: OrderSide.buy,
          rawQuantity: '5',
        );
        expect(buy2.isSuccess, isTrue);
        expect(buy2.order!.executionPrice, Money.parse('1002.20'));

        final holding = repo.currentSnapshot.holdingFor('INFY')!;
        expect(holding.quantity, 15);
        // 10001.00 + 5011.00 = 15012.00; 15012.00 / 15 = 1000.80
        expect(holding.totalInvested, Money.parse('15012.00'));
        expect(holding.avgCost, Money.parse('1000.80'));
      },
    );

    test(
      'blocks over-balance Buy and over-held Sell, removes holding at 0',
      () async {
        // TCS at ₹4,120.75 -> 25 shares = ₹1,03,018.75 > ₹1,00,000 balance
        feed.debugEmitTick('TCS', Money.parse('4120.75'));
        final overBuy = await repo.placeMarketOrder(
          symbol: 'TCS',
          side: OrderSide.buy,
          rawQuantity: '25',
        );
        expect(overBuy.isSuccess, isFalse);
        expect(overBuy.failure?.code, OrderValidationCode.insufficientBalance);

        // Buy 4 shares of ITC @ ₹478.35
        feed.debugEmitTick('ITC', Money.parse('478.35'));
        await repo.placeMarketOrder(
          symbol: 'ITC',
          side: OrderSide.buy,
          rawQuantity: '4',
        );

        // Try to sell 5 shares (only 4 held)
        final overSell = await repo.placeMarketOrder(
          symbol: 'ITC',
          side: OrderSide.sell,
          rawQuantity: '5',
        );
        expect(overSell.isSuccess, isFalse);
        expect(
          overSell.failure?.code,
          OrderValidationCode.insufficientHoldings,
        );

        // Sell all 4 @ ₹500.00 -> holding removed & wallet credited ₹2,000.00
        feed.debugEmitTick('ITC', Money.parse('500.00'));
        final fullSell = await repo.placeMarketOrder(
          symbol: 'ITC',
          side: OrderSide.sell,
          rawQuantity: '4',
        );
        expect(fullSell.isSuccess, isTrue);
        expect(repo.currentSnapshot.holdingFor('ITC'), isNull);
      },
    );

    test(
      'persists wallet balance, holdings, and order history across restarts',
      () async {
        feed.debugEmitTick('SBIN', Money.parse('800.00'));
        await repo.placeMarketOrder(
          symbol: 'SBIN',
          side: OrderSide.buy,
          rawQuantity: '5',
        );

        // Restart with new repository reading same store
        final restartedRepo = LocalPortfolioRepository(
          store: store,
          marketFeed: feed,
        );
        addTearDown(restartedRepo.dispose);

        expect(
          restartedRepo.currentSnapshot.walletBalance,
          Money.parse('96000.00'),
        );
        expect(restartedRepo.currentSnapshot.heldQuantityFor('SBIN'), 5);
        expect(restartedRepo.currentSnapshot.orders.length, 1);
        expect(restartedRepo.currentSnapshot.orders.first.symbol, 'SBIN');
      },
    );

    test(
      'persists and restores cleanly through SharedPreferencesStore',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final spStore = SharedPreferencesStore(prefs);
        final spRepo = LocalPortfolioRepository(
          store: spStore,
          marketFeed: feed,
        );

        feed.debugEmitTick('AXISBANK', Money.parse('1150.00'));
        await spRepo.placeMarketOrder(
          symbol: 'AXISBANK',
          side: OrderSide.buy,
          rawQuantity: '3',
        );
        spRepo.dispose();

        final restoredPrefs = await SharedPreferences.getInstance();
        final restoredRepo = LocalPortfolioRepository(
          store: SharedPreferencesStore(restoredPrefs),
          marketFeed: feed,
        );
        addTearDown(restoredRepo.dispose);

        expect(
          restoredRepo.currentSnapshot.walletBalance,
          Money.parse('96550.00'),
        );
        expect(restoredRepo.currentSnapshot.heldQuantityFor('AXISBANK'), 3);
        expect(restoredRepo.currentSnapshot.orders.length, 1);
      },
    );
  });
}
