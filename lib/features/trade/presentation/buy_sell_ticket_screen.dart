import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/constants/stock_universe.dart';
import '../../../core/widgets/price_flash_badge.dart';
import '../../../domain/market/market_feed.dart';
import '../../../domain/market/stock_quote.dart';
import '../../../domain/portfolio/order.dart';
import '../../../domain/portfolio/order_validation.dart';
import '../../../domain/portfolio/portfolio_repository.dart';
import '../../../domain/portfolio/portfolio_snapshot.dart';
import '../cubit/order_ticket_cubit.dart';
import '../cubit/order_ticket_state.dart';
import 'order_confirmation_screen.dart';

class BuySellTicketScreen extends StatelessWidget {
  const BuySellTicketScreen({
    super.key,
    required this.initialSymbol,
    required this.marketFeed,
    required this.portfolioRepository,
    this.initialSide = OrderSide.buy,
  });

  final String initialSymbol;
  final OrderSide initialSide;
  final MarketFeed marketFeed;
  final PortfolioRepository portfolioRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OrderTicketCubit(
        portfolioRepository: portfolioRepository,
        initialSymbol: initialSymbol,
        initialSide: initialSide,
      ),
      child: _BuySellTicketView(
        marketFeed: marketFeed,
        portfolioRepository: portfolioRepository,
      ),
    );
  }
}

class _BuySellTicketView extends StatefulWidget {
  const _BuySellTicketView({
    required this.marketFeed,
    required this.portfolioRepository,
  });

  final MarketFeed marketFeed;
  final PortfolioRepository portfolioRepository;

  @override
  State<_BuySellTicketView> createState() => _BuySellTicketViewState();
}

class _BuySellTicketViewState extends State<_BuySellTicketView> {
  final TextEditingController _qtyController = TextEditingController();

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  void _applyQuantityText(String text) {
    _qtyController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    context.read<OrderTicketCubit>().setRawQuantity(text);
  }

  void _incrementQuantity(int delta) {
    final current = int.tryParse(_qtyController.text.trim()) ?? 0;
    final next = (current < 0 ? 0 : current) + delta;
    _applyQuantityText('$next');
  }

  Future<void> _pickStock(BuildContext context, String currentSymbol) async {
    final palette = context.palette;
    final chosen = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Text(
                  'Select Stock',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: StockUniverse.all.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (ctx, index) {
                    final stock = StockUniverse.all[index];
                    final selected = stock.symbol == currentSymbol;
                    return ListTile(
                      onTap: () => Navigator.of(ctx).pop(stock.symbol),
                      title: Text(
                        stock.symbol,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? palette.accent
                              : palette.textPrimary,
                        ),
                      ),
                      subtitle: Text(
                        stock.companyName,
                        style: TextStyle(
                          fontSize: 12,
                          color: palette.textSecondary,
                        ),
                      ),
                      trailing: PriceFlashBadge(
                        quoteListenable:
                            widget.marketFeed.watchSymbol(stock.symbol),
                        priceFontSize: 14,
                        showDayChange: false,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (chosen != null && context.mounted) {
      context.read<OrderTicketCubit>().setSymbol(chosen);
    }
  }

  Future<void> _submitOrder(
    BuildContext context,
    OrderTicketState state,
    OrderValidationResult validation,
  ) async {
    final cubit = context.read<OrderTicketCubit>();
    if (!validation.isValid) {
      cubit.markSubmitAttempted();
      return;
    }

    final result = await cubit.submitOrder();
    if (!context.mounted) return;

    if (result.isSuccess) {
      final snapshot = result.snapshot!;
      final order = result.order!;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => OrderConfirmationScreen(
            order: order,
            updatedHolding: snapshot.holdingFor(order.symbol),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return BlocBuilder<OrderTicketCubit, OrderTicketState>(
      builder: (context, state) {
        final stock = StockUniverse.require(state.symbol);
        final isBuy = state.side == OrderSide.buy;
        final sideColor = isBuy ? palette.gain : palette.loss;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Market Order Ticket'),
          ),
          body: SafeArea(
            child: ValueListenableBuilder<PortfolioSnapshot>(
              valueListenable: widget.portfolioRepository.snapshotListenable,
              builder: (context, portfolio, _) {
                final holding = portfolio.holdingFor(state.symbol);
                final heldQty = holding?.quantity ?? 0;

                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          // Stock selector + live LTP header
                          Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _pickStock(context, state.symbol),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                stock.symbol,
                                                style: TextStyle(
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.w800,
                                                  color: palette.textPrimary,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Icon(
                                                Icons
                                                    .keyboard_arrow_down_rounded,
                                                size: 20,
                                                color: palette.textSecondary,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            stock.companyName,
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: palette.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PriceFlashBadge(
                                      quoteListenable: widget.marketFeed
                                          .watchSymbol(state.symbol),
                                      priceFontSize: 18,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Wallet & current holding banner
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: palette.elevatedSurface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: palette.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'AVAILABLE MARGIN',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.4,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        portfolio.walletBalance.formatInr(),
                                        style: AppTheme.numericStyle(
                                          context,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 30,
                                  color: palette.border,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'SHARES HELD',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.4,
                                          color: palette.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        holding == null
                                            ? '0 shares'
                                            : '$heldQty @ ${holding.avgCost.formatInr()}',
                                        style: AppTheme.numericStyle(
                                          context,
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Buy / Sell side toggle
                          Row(
                            children: [
                              Expanded(
                                child: _SideSegmentButton(
                                  key: const ValueKey('side_buy_button'),
                                  label: 'BUY',
                                  selected: isBuy,
                                  activeColor: palette.gain,
                                  onTap: () => context
                                      .read<OrderTicketCubit>()
                                      .setSide(OrderSide.buy),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _SideSegmentButton(
                                  key: const ValueKey('side_sell_button'),
                                  label: 'SELL',
                                  selected: !isBuy,
                                  activeColor: palette.loss,
                                  onTap: () => context
                                      .read<OrderTicketCubit>()
                                      .setSide(OrderSide.sell),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Quantity input (allows raw text including '.' or '-'
                          // so fractional/negative validation errors show inline)
                          Text(
                            'Quantity (Market Order)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            key: const ValueKey('order_quantity_field'),
                            controller: _qtyController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            style: AppTheme.numericStyle(
                              context,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Enter shares (e.g. 5)',
                              suffixText: 'SHARES',
                              suffixStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: palette.textSecondary,
                              ),
                            ),
                            onChanged: (value) => context
                                .read<OrderTicketCubit>()
                                .setRawQuantity(value),
                          ),
                          const SizedBox(height: 10),

                          // Quick-fill quantity chips
                          ValueListenableBuilder<StockQuote>(
                            valueListenable:
                                widget.marketFeed.watchSymbol(state.symbol),
                            builder: (context, quote, _) {
                              final maxQty = isBuy
                                  ? portfolio.walletBalance
                                      .maxWholeUnitsAt(quote.lastPrice)
                                  : heldQty;

                              return Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  _QuickQtyChip(
                                    label: '+1',
                                    onTap: () => _incrementQuantity(1),
                                  ),
                                  _QuickQtyChip(
                                    label: '+5',
                                    onTap: () => _incrementQuantity(5),
                                  ),
                                  _QuickQtyChip(
                                    label: '+10',
                                    onTap: () => _incrementQuantity(10),
                                  ),
                                  _QuickQtyChip(
                                    label: 'MAX ($maxQty)',
                                    onTap: maxQty > 0
                                        ? () => _applyQuantityText('$maxQty')
                                        : null,
                                  ),
                                  if (state.rawQuantity.isNotEmpty)
                                    _QuickQtyChip(
                                      label: 'Clear',
                                      onTap: () => _applyQuantityText(''),
                                    ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 16),

                          // Real-time projected order value & inline validation
                          ValueListenableBuilder<StockQuote>(
                            valueListenable:
                                widget.marketFeed.watchSymbol(state.symbol),
                            builder: (context, quote, _) {
                              final validation = OrderValidator.validate(
                                symbol: state.symbol,
                                side: state.side,
                                rawQuantity: state.rawQuantity,
                                liveLtp: quote.lastPrice,
                                walletBalance: portfolio.walletBalance,
                                heldQuantity: heldQty,
                              );

                              final displayError = state.submitError ??
                                  ((state.rawQuantity.isNotEmpty ||
                                          state.hasAttemptedSubmit)
                                      ? validation.errorMessage
                                      : null);

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        children: [
                                          _SummaryRow(
                                            label: 'Execution Type',
                                            value: 'Market (Instant LTP)',
                                          ),
                                          const SizedBox(height: 8),
                                          _SummaryRow(
                                            label: 'Live Market Price',
                                            value: quote.lastPrice.formatInr(),
                                          ),
                                          const Divider(height: 20),
                                          _SummaryRow(
                                            label: isBuy
                                                ? 'Projected Order Value'
                                                : 'Projected Proceeds',
                                            value: validation
                                                        .projectedOrderValue !=
                                                    null
                                                ? validation
                                                    .projectedOrderValue!
                                                    .formatInr()
                                                : '—',
                                            emphasize: true,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (displayError != null) ...[
                                    const SizedBox(height: 12),
                                    Container(
                                      key: const ValueKey(
                                        'order_validation_error',
                                      ),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: palette.loss
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: palette.loss
                                              .withValues(alpha: 0.5),
                                        ),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Icon(
                                            Icons.error_outline_rounded,
                                            size: 18,
                                            color: palette.loss,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              displayError,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: palette.loss,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    // Bottom sticky Submit CTA bound to real-time validation
                    ValueListenableBuilder<StockQuote>(
                      valueListenable:
                          widget.marketFeed.watchSymbol(state.symbol),
                      builder: (context, quote, _) {
                        final validation = OrderValidator.validate(
                          symbol: state.symbol,
                          side: state.side,
                          rawQuantity: state.rawQuantity,
                          liveLtp: quote.lastPrice,
                          walletBalance: portfolio.walletBalance,
                          heldQuantity: heldQty,
                        );
                        final allowPress = !state.isSubmitting &&
                            (validation.isValid ||
                                state.rawQuantity.trim().isEmpty);

                        return Container(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            border: Border(
                              top: BorderSide(color: palette.border),
                            ),
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: FilledButton(
                              key: const ValueKey('submit_order_button'),
                              style: FilledButton.styleFrom(
                                backgroundColor: sideColor,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                    palette.elevatedSurface,
                                disabledForegroundColor: palette.textSecondary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: allowPress
                                  ? () =>
                                      _submitOrder(context, state, validation)
                                  : null,
                              child: state.isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      validation.isValid
                                          ? '${state.side.label} ${validation.parsedQuantity} ${state.symbol} · ${validation.projectedOrderValue!.formatInr()}'
                                          : '${state.side.label} ${state.symbol}',
                                      style: AppTheme.numericStyle(
                                        context,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: allowPress
                                            ? Colors.white
                                            : palette.textSecondary,
                                      ),
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _SideSegmentButton extends StatelessWidget {
  const _SideSegmentButton({
    super.key,
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: 0.18)
              : palette.elevatedSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? activeColor : palette.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: selected ? activeColor : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _QuickQtyChip extends StatelessWidget {
  const _QuickQtyChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ActionChip(
      label: Text(label),
      labelStyle: AppTheme.numericStyle(
        context,
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: onTap != null ? palette.textPrimary : palette.textSecondary,
      ),
      backgroundColor: palette.elevatedSurface,
      side: BorderSide(color: palette.border),
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: emphasize ? 14 : 13,
            fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
            color: emphasize ? palette.textPrimary : palette.textSecondary,
          ),
        ),
        Text(
          value,
          style: AppTheme.numericStyle(
            context,
            fontSize: emphasize ? 16 : 13.5,
            fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
            color: palette.textPrimary,
          ),
        ),
      ],
    );
  }
}
