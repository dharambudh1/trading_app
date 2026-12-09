import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';
import 'holding.dart';
import 'order.dart';

class PortfolioSnapshot extends Equatable {
  PortfolioSnapshot({
    required this.walletBalance,
    required Map<String, Holding> holdings,
    required List<OrderRecord> orders,
  })  : holdings = Map<String, Holding>.unmodifiable(holdings),
        orders = List<OrderRecord>.unmodifiable(orders);

  static final Money defaultInitialBalance = Money.fromRupees(100000);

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

  Holding? holdingFor(String symbol) => holdings[symbol];

  int heldQuantityFor(String symbol) => holdings[symbol]?.quantity ?? 0;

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

  Map<String, dynamic> toJson() => {
        'walletBalancePaise': walletBalance.paise,
        'holdings': [for (final h in holdings.values) h.toJson()],
        'orders': [for (final o in orders) o.toJson()],
      };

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

  @override
  List<Object?> get props => [walletBalance, holdings, orders];
}
