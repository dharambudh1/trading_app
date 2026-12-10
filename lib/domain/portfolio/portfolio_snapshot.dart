import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';
import 'holding.dart';
import 'order.dart';

class PortfolioSnapshot extends Equatable {
  PortfolioSnapshot({
    required this.walletBalance,
    required Map<String, Holding> holdings,
    required List<OrderRecord> orders,
  }) : holdings = Map<String, Holding>.unmodifiable(holdings),
       orders = List<OrderRecord>.unmodifiable(orders);

  static final Money defaultInitialBalance = Money.fromRupees(100000);

  // Creates a fresh portfolio with default INR 1,00,000 balance and no holdings.
  factory PortfolioSnapshot.initial() {
    return PortfolioSnapshot(
      walletBalance: defaultInitialBalance,
      holdings: const {},
      orders: const [],
    );
  }

  final Money walletBalance;
  final Map<String, Holding> holdings;
  final List<OrderRecord> orders;

  // Returns the open Holding for symbol, or null when not owned.
  Holding? holdingFor(String symbol) => holdings[symbol];

  // Returns held share count for symbol, defaulting to 0 when absent.
  int heldQuantityFor(String symbol) => holdings[symbol]?.quantity ?? 0;

  // Returns a copy of PortfolioSnapshot with updated fields.
  PortfolioSnapshot copyWith({
    Money? walletBalance,
    Map<String, Holding>? holdings,
    List<OrderRecord>? orders,
  }) {
    return PortfolioSnapshot(
      walletBalance: walletBalance ?? this.walletBalance,
      holdings: holdings ?? this.holdings,
      orders: orders ?? this.orders,
    );
  }

  // Serializes wallet balance, holdings, and order history to JSON.
  Map<String, dynamic> toJson() => {
    'walletBalancePaise': walletBalance.paise,
    // Converts each Holding entity into its JSON map representation.
    'holdings': [for (final h in holdings.values) h.toJson()],
    // Converts each OrderRecord entity into its JSON map representation.
    'orders': [for (final o in orders) o.toJson()],
  };

  // Reconstructs a PortfolioSnapshot safely from stored JSON data.
  factory PortfolioSnapshot.fromJson(Map<String, dynamic> json) {
    final balancePaise = json['walletBalancePaise'] as int?;
    final rawHoldings = (json['holdings'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Holding.fromJson);
    final rawOrders = (json['orders'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(OrderRecord.fromJson)
        .toList();

    return PortfolioSnapshot(
      walletBalance: balancePaise == null
          ? defaultInitialBalance
          : Money.fromPaise(balancePaise),
      holdings: {
        for (final h in rawHoldings)
          if (h.quantity > 0) h.symbol: h,
      },
      orders: rawOrders,
    );
  }

  // Returns Equatable properties for portfolio snapshot comparison.
  @override
  List<Object?> get props => [walletBalance, holdings, orders];
}
