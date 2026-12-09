import '../../core/money/money.dart';
import 'order.dart';

class OrderValidationResult {
  const OrderValidationResult({
    this.parsedQuantity,
    this.projectedOrderValue,
    this.errorMessage,
  });

  final int? parsedQuantity;
  final Money? projectedOrderValue;
  final String? errorMessage;

  bool get isValid =>
      errorMessage == null &&
      parsedQuantity != null &&
      projectedOrderValue != null;
}

abstract final class OrderValidator {
  static const int maxSingleOrderQuantity = 1000000;

  /// Validates [rawQuantity] against [liveLtp], [walletBalance], and
  /// [heldQuantity] for the given [side].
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
        errorMessage: 'Enter quantity to place an order.',
      );
    }

    if (trimmed.contains('.')) {
      return const OrderValidationResult(
        errorMessage: 'Fractional quantities are not allowed.',
      );
    }

    final bigQty = BigInt.tryParse(trimmed);
    if (bigQty == null) {
      return const OrderValidationResult(
        errorMessage: 'Enter a valid whole number quantity.',
      );
    }

    if (bigQty <= BigInt.zero) {
      return const OrderValidationResult(
        errorMessage: 'Quantity must be a positive whole number.',
      );
    }

    if (bigQty > BigInt.from(maxSingleOrderQuantity)) {
      return const OrderValidationResult(
        errorMessage: 'Maximum order quantity is 10,00,000 shares.',
      );
    }

    final qty = bigQty.toInt();
    final orderValue = liveLtp.tryMultiplyByQty(qty);
    if (orderValue == null) {
      return const OrderValidationResult(
        errorMessage: 'Order value exceeds supported range.',
      );
    }

    if (side == OrderSide.buy && orderValue > walletBalance) {
      return OrderValidationResult(
        parsedQuantity: qty,
        projectedOrderValue: orderValue,
        errorMessage:
            'Insufficient balance. Needed ${orderValue.formatInr()}, available ${walletBalance.formatInr()}.',
      );
    }

    if (side == OrderSide.sell && qty > heldQuantity) {
      final msg = heldQuantity == 0
          ? 'You do not hold any $symbol shares to sell.'
          : 'Insufficient holdings. Held $heldQuantity ${heldQuantity == 1 ? 'share' : 'shares'}, entered $qty.';
      return OrderValidationResult(
        parsedQuantity: qty,
        projectedOrderValue: orderValue,
        errorMessage: msg,
      );
    }

    return OrderValidationResult(
      parsedQuantity: qty,
      projectedOrderValue: orderValue,
    );
  }
}
