import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/portfolio/order.dart';
import '../../../domain/portfolio/portfolio_repository.dart';
import 'order_ticket_state.dart';

class OrderTicketCubit extends Cubit<OrderTicketState> {
  OrderTicketCubit({
    required this._portfolioRepository,
    required String initialSymbol,
    OrderSide initialSide = OrderSide.buy,
  }) : super(
          OrderTicketState(
            symbol: initialSymbol,
            side: initialSide,
          ),
        );

  final PortfolioRepository _portfolioRepository;

  void setSymbol(String symbol) {
    if (state.symbol == symbol) return;
    emit(
      state.copyWith(
        symbol: symbol,
        submitError: () => null,
      ),
    );
  }

  void setSide(OrderSide side) {
    if (state.side == side) return;
    emit(
      state.copyWith(
        side: side,
        submitError: () => null,
      ),
    );
  }

  void setRawQuantity(String rawQuantity) {
    if (state.rawQuantity == rawQuantity) return;
    emit(
      state.copyWith(
        rawQuantity: rawQuantity,
        submitError: () => null,
      ),
    );
  }

  void markSubmitAttempted() {
    if (!state.hasAttemptedSubmit) {
      emit(state.copyWith(hasAttemptedSubmit: true));
    }
  }

  Future<OrderExecutionResult> submitOrder() async {
    if (state.isSubmitting) {
      return OrderExecutionResult.failure('Order submission already in progress.');
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        hasAttemptedSubmit: true,
        submitError: () => null,
      ),
    );

    final result = await _portfolioRepository.placeMarketOrder(
      symbol: state.symbol,
      side: state.side,
      rawQuantity: state.rawQuantity,
    );

    if (!isClosed) {
      emit(
        state.copyWith(
          isSubmitting: false,
          submitError: () => result.isSuccess ? null : result.errorMessage,
        ),
      );
    }

    return result;
  }
}
