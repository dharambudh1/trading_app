import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/portfolio/order.dart';
import '../../../domain/portfolio/order_validation.dart';
import '../../../domain/portfolio/portfolio_repository.dart';
import 'order_ticket_state.dart';

class OrderTicketCubit extends Cubit<OrderTicketState> {
  OrderTicketCubit({
    required this._portfolioRepository,
    required String initialSymbol,
    OrderSide initialSide = OrderSide.buy,
  }) : super(OrderTicketState(symbol: initialSymbol, side: initialSide));

  final PortfolioRepository _portfolioRepository;

  // Selects a different stock symbol and clears stale submit error feedback.
  void setSymbol(String symbol) {
    if (state.symbol == symbol) return;
    emit(
      state.copyWith(
        symbol: symbol,
        // Clears prior server/validation failure when changing stock.
        submitFailure: () => null,
      ),
    );
  }

  // Switches between buy and sell sides and clears stale submit error feedback.
  void setSide(OrderSide side) {
    if (state.side == side) return;
    emit(
      state.copyWith(
        side: side,
        // Clears prior validation error when switching order side.
        submitFailure: () => null,
      ),
    );
  }

  // Updates entered raw share quantity and clears prior submit error feedback.
  void setRawQuantity(String rawQuantity) {
    if (state.rawQuantity == rawQuantity) return;
    emit(
      state.copyWith(
        rawQuantity: rawQuantity,
        // Clears stale error message while the user edits share quantity.
        submitFailure: () => null,
      ),
    );
  }

  // Flags that the user attempted submission so inline validation errors surface.
  void markSubmitAttempted() {
    if (!state.hasAttemptedSubmit) {
      emit(state.copyWith(hasAttemptedSubmit: true));
    }
  }

  // Executes the market order through PortfolioRepository and guards duplicate taps.
  Future<OrderExecutionResult> submitOrder() async {
    if (state.isSubmitting) {
      return OrderExecutionResult.failure(
        const OrderValidationFailure(OrderValidationCode.alreadySubmitting),
      );
    }

    if (isClosed) {
      return OrderExecutionResult.failure(
        const OrderValidationFailure(OrderValidationCode.generic),
      );
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        hasAttemptedSubmit: true,
        submitFailure: () => null,
      ),
    );

    try {
      final result = await _portfolioRepository.placeMarketOrder(
        symbol: state.symbol,
        side: state.side,
        rawQuantity: state.rawQuantity,
      );

      if (!isClosed) {
        emit(
          state.copyWith(
            isSubmitting: false,
            submitFailure: () => result.isSuccess ? null : result.failure,
          ),
        );
      }

      return result;
    } catch (_) {
      const failure = OrderValidationFailure(OrderValidationCode.generic);
      if (!isClosed) {
        emit(state.copyWith(isSubmitting: false, submitFailure: () => failure));
      }
      return OrderExecutionResult.failure(failure);
    }
  }
}
