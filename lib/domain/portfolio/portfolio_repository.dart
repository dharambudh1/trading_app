import 'package:flutter/foundation.dart';

import 'order.dart';
import 'portfolio_snapshot.dart';

class OrderExecutionResult {
  const OrderExecutionResult._({
    this.order,
    this.snapshot,
    this.errorMessage,
  });

  factory OrderExecutionResult.success({
    required OrderRecord order,
    required PortfolioSnapshot snapshot,
  }) {
    return OrderExecutionResult._(order: order, snapshot: snapshot);
  }

  factory OrderExecutionResult.failure(String errorMessage) {
    return OrderExecutionResult._(errorMessage: errorMessage);
  }

  final OrderRecord? order;
  final PortfolioSnapshot? snapshot;
  final String? errorMessage;

  bool get isSuccess => order != null && errorMessage == null;
}

abstract interface class PortfolioRepository {
  ValueListenable<PortfolioSnapshot> get snapshotListenable;
  PortfolioSnapshot get currentSnapshot;

  Future<OrderExecutionResult> placeMarketOrder({
    required String symbol,
    required OrderSide side,
    required String rawQuantity,
  });

  Future<void> resetDemoAccount();

  void dispose();
}
