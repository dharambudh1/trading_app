import 'package:equatable/equatable.dart';

import '../../../domain/portfolio/order.dart';
import '../../../domain/portfolio/order_validation.dart';

class OrderTicketState extends Equatable {
  const OrderTicketState({
    required this.symbol,
    this.side = OrderSide.buy,
    this.rawQuantity = '',
    this.isSubmitting = false,
    this.hasAttemptedSubmit = false,
    this.submitFailure,
  });

  final String symbol;
  final OrderSide side;
  final String rawQuantity;
  final bool isSubmitting;
  final bool hasAttemptedSubmit;
  final OrderValidationFailure? submitFailure;

  // Returns a copy of OrderTicketState with the specified overrides.
  OrderTicketState copyWith({
    String? symbol,
    OrderSide? side,
    String? rawQuantity,
    bool? isSubmitting,
    bool? hasAttemptedSubmit,
    OrderValidationFailure? Function()? submitFailure,
  }) {
    return OrderTicketState(
      symbol: symbol ?? this.symbol,
      side: side ?? this.side,
      rawQuantity: rawQuantity ?? this.rawQuantity,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      hasAttemptedSubmit: hasAttemptedSubmit ?? this.hasAttemptedSubmit,
      submitFailure: submitFailure != null
          ? submitFailure()
          : this.submitFailure,
    );
  }

  // Returns Equatable properties for OrderTicketState comparison.
  @override
  List<Object?> get props => [
    symbol,
    side,
    rawQuantity,
    isSubmitting,
    hasAttemptedSubmit,
    submitFailure,
  ];
}
