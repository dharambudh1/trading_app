import 'package:flutter/foundation.dart';

import 'order.dart';
import 'order_validation.dart';
import 'portfolio_snapshot.dart';

class OrderExecutionResult {
  const OrderExecutionResult._({
    this.order,
    this.snapshot,
    this.failure,
  });

  factory OrderExecutionResult.success({
    required OrderRecord order,
    required PortfolioSnapshot snapshot,
  }) {
    return OrderExecutionResult._(order: order, snapshot: snapshot);
  }

  factory OrderExecutionResult.failure(OrderValidationFailure failure) {
    return OrderExecutionResult._(failure: failure);
  }

  final OrderRecord? order;
  final PortfolioSnapshot? snapshot;
  final OrderValidationFailure? failure;

  bool get isSuccess => order != null && failure == null;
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
