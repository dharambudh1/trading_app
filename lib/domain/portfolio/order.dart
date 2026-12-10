import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';

enum OrderSide { buy, sell }

enum OrderStatus { executed }

class OrderRecord extends Equatable {
  const OrderRecord({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPrice,
    required this.orderValue,
    required this.balanceAfter,
    required this.executedAt,
    this.status = OrderStatus.executed,
  });

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final Money executionPrice;
  final Money orderValue;
  final Money balanceAfter;
  final DateTime executedAt;
  final OrderStatus status;

  // Serializes an executed order record to a JSON map for local persistence.
  Map<String, dynamic> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side.name,
    'quantity': quantity,
    'executionPricePaise': executionPrice.paise,
    'orderValuePaise': orderValue.paise,
    'balanceAfterPaise': balanceAfter.paise,
    'executedAt': executedAt.toIso8601String(),
    'status': status.name,
  };

  // Parses a stored JSON map back into an OrderRecord object.
  factory OrderRecord.fromJson(Map<String, dynamic> json) {
    final sideName = json['side'] as String;
    return OrderRecord(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: sideName == 'sell' ? OrderSide.sell : OrderSide.buy,
      quantity: json['quantity'] as int,
      executionPrice: Money.fromPaise(json['executionPricePaise'] as int),
      orderValue: Money.fromPaise(json['orderValuePaise'] as int),
      balanceAfter: Money.fromPaise(json['balanceAfterPaise'] as int),
      executedAt: DateTime.parse(json['executedAt'] as String),
      status: OrderStatus.executed,
    );
  }

  // Returns Equatable value properties for OrderRecord comparison.
  @override
  List<Object?> get props => [
    id,
    symbol,
    side,
    quantity,
    executionPrice,
    orderValue,
    balanceAfter,
    executedAt,
    status,
  ];
}
