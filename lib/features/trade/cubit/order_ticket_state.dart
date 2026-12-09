import 'package:equatable/equatable.dart';

import '../../../domain/portfolio/order.dart';

class OrderTicketState extends Equatable {
  const OrderTicketState({
    required this.symbol,
    this.side = OrderSide.buy,
    this.rawQuantity = '',
    this.isSubmitting = false,
    this.hasAttemptedSubmit = false,
    this.submitError,
  });

  final String symbol;
  final OrderSide side;
  final String rawQuantity;
  final bool isSubmitting;
  final bool hasAttemptedSubmit;
  final String? submitError;

  OrderTicketState copyWith({
    String? symbol,
    OrderSide? side,
    String? rawQuantity,
    bool? isSubmitting,
    bool? hasAttemptedSubmit,
    String? Function()? submitError,
  }) {
    return OrderTicketState(
      symbol: symbol ?? this.symbol,
      side: side ?? this.side,
      rawQuantity: rawQuantity ?? this.rawQuantity,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      hasAttemptedSubmit: hasAttemptedSubmit ?? this.hasAttemptedSubmit,
      submitError: submitError != null ? submitError() : this.submitError,
    );
  }

  @override
  List<Object?> get props => [
        symbol,
        side,
        rawQuantity,
        isSubmitting,
        hasAttemptedSubmit,
        submitError,
      ];
}
