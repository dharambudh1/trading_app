import 'package:flutter/foundation.dart';

import 'order.dart';
import 'order_validation.dart';
import 'portfolio_snapshot.dart';

class OrderExecutionResult {
  const OrderExecutionResult._({this.order, this.snapshot, this.failure});

  // Creates a successful order execution outcome containing order and snapshot.
  factory OrderExecutionResult.success({
    required OrderRecord order,
    required PortfolioSnapshot snapshot,
  }) {
    return OrderExecutionResult._(order: order, snapshot: snapshot);
  }

  // Creates a failed order execution outcome with a typed validation error.
  factory OrderExecutionResult.failure(OrderValidationFailure failure) {
    return OrderExecutionResult._(failure: failure);
  }

  final OrderRecord? order;
  final PortfolioSnapshot? snapshot;
  final OrderValidationFailure? failure;

  // Returns true when the order succeeded without validation errors.
  bool get isSuccess => order != null && failure == null;
}

abstract interface class PortfolioRepository {
  // Exposes live reactive updates whenever wallet, holdings, or orders change.
  ValueListenable<PortfolioSnapshot> get snapshotListenable;

  // Returns the latest synchronous portfolio snapshot.
  PortfolioSnapshot get currentSnapshot;

  // Executes a market buy or sell order using atomic live LTP and local persistence.
  Future<OrderExecutionResult> placeMarketOrder({
    required String symbol,
    required OrderSide side,
    required String rawQuantity,
  });

  // Resets wallet, holdings, and orders back to initial demo balance.
  Future<void> resetDemoAccount();

  // Releases internal portfolio state notifiers.
  void dispose();
}
