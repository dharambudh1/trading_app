import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/stock_universe.dart';
import '../../core/money/money.dart';
import '../../core/storage/key_value_store.dart';
import '../../core/storage/storage_keys.dart';
import '../../domain/market/market_feed.dart';
import '../../domain/portfolio/holding.dart';
import '../../domain/portfolio/order.dart';
import '../../domain/portfolio/order_validation.dart';
import '../../domain/portfolio/portfolio_repository.dart';
import '../../domain/portfolio/portfolio_snapshot.dart';

class LocalPortfolioRepository implements PortfolioRepository {
  LocalPortfolioRepository({
    required this._store,
    required this._marketFeed,
    Uuid? uuid,
  }) : _uuid = uuid ?? const Uuid(),
       _snapshotNotifier = ValueNotifier<PortfolioSnapshot>(
         _loadInitial(_store),
       );

  final KeyValueStore _store;
  final MarketFeed _marketFeed;
  final Uuid _uuid;
  final ValueNotifier<PortfolioSnapshot> _snapshotNotifier;

  // Returns the ValueListenable emitting portfolio snapshot updates.
  @override
  ValueListenable<PortfolioSnapshot> get snapshotListenable =>
      _snapshotNotifier;

  // Returns the latest immutable portfolio snapshot synchronously.
  @override
  PortfolioSnapshot get currentSnapshot => _snapshotNotifier.value;

  // Loads persisted wallet, holdings, and orders safely on repository startup.
  static PortfolioSnapshot _loadInitial(KeyValueStore store) {
    final raw = store.getString(StorageKeys.portfolio);
    if (raw == null || raw.trim().isEmpty) {
      return PortfolioSnapshot.initial();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return PortfolioSnapshot.initial();
      }
      final parsed = PortfolioSnapshot.fromJson(decoded);
      final sanitizedHoldings = <String, Holding>{
        for (final entry in parsed.holdings.entries)
          if (StockUniverse.contains(entry.key) && entry.value.quantity > 0)
            entry.key: entry.value,
      };
      // Filters out any historical orders referencing unknown stock symbols.
      final sanitizedOrders = parsed.orders
          .where((o) => StockUniverse.contains(o.symbol))
          .toList();

      return PortfolioSnapshot(
        walletBalance: parsed.walletBalance < Money.zero
            ? Money.zero
            : parsed.walletBalance,
        holdings: sanitizedHoldings,
        orders: sanitizedOrders,
      );
    } catch (_) {
      return PortfolioSnapshot.initial();
    }
  }

  // Validates and executes a market buy/sell order at current live LTP.
  @override
  Future<OrderExecutionResult> placeMarketOrder({
    required String symbol,
    required OrderSide side,
    required String rawQuantity,
  }) async {
    if (!StockUniverse.contains(symbol)) {
      return OrderExecutionResult.failure(
        OrderValidationFailure(
          OrderValidationCode.unknownSymbol,
          symbol: symbol,
        ),
      );
    }

    final snapshot = _snapshotNotifier.value;
    // Capture live LTP atomically at the exact moment of submission.
    final executionLtp = _marketFeed.currentQuote(symbol).lastPrice;
    final heldQty = snapshot.heldQuantityFor(symbol);

    final validation = OrderValidator.validate(
      symbol: symbol,
      side: side,
      rawQuantity: rawQuantity,
      liveLtp: executionLtp,
      walletBalance: snapshot.walletBalance,
      heldQuantity: heldQty,
    );

    if (!validation.isValid) {
      return OrderExecutionResult.failure(
        validation.failure ??
            const OrderValidationFailure(OrderValidationCode.generic),
      );
    }

    final qty = validation.parsedQuantity!;
    final orderValue = validation.projectedOrderValue!;
    final nextHoldings = Map<String, Holding>.from(snapshot.holdings);
    late final Money nextBalance;

    if (side == OrderSide.buy) {
      nextBalance = snapshot.walletBalance - orderValue;
      final existing = nextHoldings[symbol];
      if (existing == null) {
        nextHoldings[symbol] = Holding(
          symbol: symbol,
          quantity: qty,
          totalInvested: orderValue,
        );
      } else {
        nextHoldings[symbol] = existing.copyWith(
          quantity: existing.quantity + qty,
          totalInvested: existing.totalInvested + orderValue,
        );
      }
    } else {
      nextBalance = snapshot.walletBalance + orderValue;
      final existing = nextHoldings[symbol]!;
      if (qty == existing.quantity) {
        nextHoldings.remove(symbol);
      } else {
        final costRemoved = existing.totalInvested.scaleHalfUp(
          qty,
          existing.quantity,
        );
        nextHoldings[symbol] = existing.copyWith(
          quantity: existing.quantity - qty,
          totalInvested: existing.totalInvested - costRemoved,
        );
      }
    }

    final order = OrderRecord(
      id: 'ORD-${_uuid.v4().substring(0, 8).toUpperCase()}',
      symbol: symbol,
      side: side,
      quantity: qty,
      executionPrice: executionLtp,
      orderValue: orderValue,
      balanceAfter: nextBalance,
      executedAt: DateTime.now(),
    );

    final nextSnapshot = snapshot.copyWith(
      walletBalance: nextBalance,
      holdings: nextHoldings,
      orders: [order, ...snapshot.orders],
    );

    _snapshotNotifier.value = nextSnapshot;
    await _persist(nextSnapshot);

    return OrderExecutionResult.success(order: order, snapshot: nextSnapshot);
  }

  // Clears local portfolio history and restores initial demo wallet funds.
  @override
  Future<void> resetDemoAccount() async {
    final fresh = PortfolioSnapshot.initial();
    _snapshotNotifier.value = fresh;
    await _persist(fresh);
  }

  // Serializes and saves the portfolio snapshot into local KeyValueStore.
  Future<void> _persist(PortfolioSnapshot snapshot) {
    return _store.setString(
      StorageKeys.portfolio,
      jsonEncode(snapshot.toJson()),
    );
  }

  // Disposes the internal snapshot ValueNotifier.
  @override
  void dispose() {
    _snapshotNotifier.dispose();
  }
}
