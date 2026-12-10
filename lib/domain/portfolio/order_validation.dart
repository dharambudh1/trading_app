import 'package:equatable/equatable.dart';

import '../../core/money/money.dart';
import 'order.dart';

enum OrderValidationCode {
  empty,
  fractional,
  invalidNumber,
  nonPositive,
  maxQtyExceeded,
  valueOverflow,
  insufficientBalance,
  noHoldingToSell,
  insufficientHoldings,
  unknownSymbol,
  alreadySubmitting,
  generic,
}

class OrderValidationFailure extends Equatable {
  const OrderValidationFailure(
    this.code, {
    this.symbol,
    this.needed,
    this.available,
    this.held,
    this.entered,
  });

  final OrderValidationCode code;
  final String? symbol;
  final Money? needed;
  final Money? available;
  final int? held;
  final int? entered;

  // Returns Equatable properties for OrderValidationFailure equality.
  @override
  List<Object?> get props => [code, symbol, needed, available, held, entered];
}

class OrderValidationResult {
  const OrderValidationResult({
    this.parsedQuantity,
    this.projectedOrderValue,
    this.failure,
  });

  final int? parsedQuantity;
  final Money? projectedOrderValue;
  final OrderValidationFailure? failure;

  // Returns true when validation passed with parsed quantity and value.
  bool get isValid =>
      failure == null && parsedQuantity != null && projectedOrderValue != null;
}

abstract final class OrderValidator {
  static const int maxSingleOrderQuantity = 1000000;

  /// Validates [rawQuantity] against [liveLtp], [walletBalance], and
  /// [heldQuantity] for the given [side] using pure typed domain codes.
  static OrderValidationResult validate({
    required String symbol,
    required OrderSide side,
    required String rawQuantity,
    required Money liveLtp,
    required Money walletBalance,
    required int heldQuantity,
  }) {
    final trimmed = rawQuantity.trim();
    if (trimmed.isEmpty) {
      return const OrderValidationResult(
        failure: OrderValidationFailure(OrderValidationCode.empty),
      );
    }

    if (trimmed.contains('.')) {
      return const OrderValidationResult(
        failure: OrderValidationFailure(OrderValidationCode.fractional),
      );
    }

    final bigQty = BigInt.tryParse(trimmed);
    if (bigQty == null) {
      return const OrderValidationResult(
        failure: OrderValidationFailure(OrderValidationCode.invalidNumber),
      );
    }

    if (bigQty <= BigInt.zero) {
      return const OrderValidationResult(
        failure: OrderValidationFailure(OrderValidationCode.nonPositive),
      );
    }

    if (bigQty > BigInt.from(maxSingleOrderQuantity)) {
      return const OrderValidationResult(
        failure: OrderValidationFailure(OrderValidationCode.maxQtyExceeded),
      );
    }

    final qty = bigQty.toInt();
    final orderValue = liveLtp.tryMultiplyByQty(qty);
    if (orderValue == null) {
      return const OrderValidationResult(
        failure: OrderValidationFailure(OrderValidationCode.valueOverflow),
      );
    }

    if (side == OrderSide.buy && orderValue > walletBalance) {
      return OrderValidationResult(
        parsedQuantity: qty,
        projectedOrderValue: orderValue,
        failure: OrderValidationFailure(
          OrderValidationCode.insufficientBalance,
          needed: orderValue,
          available: walletBalance,
        ),
      );
    }

    if (side == OrderSide.sell && qty > heldQuantity) {
      return OrderValidationResult(
        parsedQuantity: qty,
        projectedOrderValue: orderValue,
        failure: heldQuantity == 0
            ? OrderValidationFailure(
                OrderValidationCode.noHoldingToSell,
                symbol: symbol,
              )
            : OrderValidationFailure(
                OrderValidationCode.insufficientHoldings,
                held: heldQuantity,
                entered: qty,
              ),
      );
    }

    return OrderValidationResult(
      parsedQuantity: qty,
      projectedOrderValue: orderValue,
    );
  }
}
