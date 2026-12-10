import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/constants/stock_universe.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/widgets/app_bottom_sheet_surface.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/odometer_text.dart';
import '../../../core/widgets/price_flash_badge.dart';
import '../../../core/widgets/sliding_segment_control.dart';
import '../../../domain/market/market_feed.dart';
import '../../../domain/market/stock_quote.dart';
import '../../../domain/portfolio/order.dart';
import '../../../domain/portfolio/order_validation.dart';
import '../../../domain/portfolio/portfolio_repository.dart';
import '../../../domain/portfolio/portfolio_snapshot.dart';
import '../cubit/order_ticket_cubit.dart';
import '../cubit/order_ticket_state.dart';
import 'order_confirmation_screen.dart';

/// Market buy/sell ticket screen wired cleanly to live LTP and portfolio state.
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
  // Wraps the interactive ticket form in a scoped OrderTicketCubit.
  Widget build(BuildContext context) {
    return BlocProvider(
      // Instantiates the ticket cubit pre-filled with [initialSymbol] and side.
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

/// Stateful form content owning quantity TextEditingController and stock picker.
class _BuySellTicketView extends StatefulWidget {
  const _BuySellTicketView({
    required this.marketFeed,
    required this.portfolioRepository,
  });

  final MarketFeed marketFeed;
  final PortfolioRepository portfolioRepository;

  @override
  // Creates mutable state managing quantity text controller and submission.
  State<_BuySellTicketView> createState() => _BuySellTicketViewState();
}

class _BuySellTicketViewState extends State<_BuySellTicketView> {
  final TextEditingController _qtyController = TextEditingController();

  @override
  // Disposes quantity controller safely on ticket close.
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  // Syncs quick-qty pills into both text controller cursor and cubit state.
  void _applyQuantityText(String text) {
    _qtyController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    context.read<OrderTicketCubit>().setRawQuantity(text);
  }

  // Adds [delta] shares to the current valid quantity input.
  void _incrementQuantity(int delta) {
    final current = int.tryParse(_qtyController.text.trim()) ?? 0;
    final next = (current < 0 ? 0 : current) + delta;
    _applyQuantityText('$next');
  }

  // Opens modal stock selector so user can switch between all 10 NSE stocks.
  Future<void> _pickStock(BuildContext context, String currentSymbol) async {
    final chosen = await SafeNav.showSheet<String>(
      context: context,
      // Renders themed list of all 10 stocks with live prices.
      builder: (ctx) {
        final sheetPalette = ctx.palette;
        final sheetL10n = ctx.l10n;
        return AppBottomSheetSurface(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                  child: Text(
                    sheetL10n.selectStockTitle,
                    style: AppTheme.displayStyle(
                      ctx,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const Divider(),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: StockUniverse.all.length,
                    // Renders divider inset beneath stock names.
                    separatorBuilder: (_, _) => const Divider(indent: 18),
                    // Builds a selectable stock row inside the picker sheet.
                    itemBuilder: (ctx, index) {
                      final stock = StockUniverse.all[index];
                      final selected = stock.symbol == currentSymbol;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 2,
                        ),
                        // Selects [stock.symbol] and closes picker cleanly.
                        onTap: () => SafeNav.pop(ctx, stock.symbol),
                        title: Text(
                          stock.symbol,
                          style: AppTheme.tickerStyle(
                            ctx,
                            fontSize: 15,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          stock.companyName,
                          style: TextStyle(
                            fontSize: 12,
                            color: sheetPalette.textSecondary,
                          ),
                        ),
                        trailing: PriceFlashBadge(
                          quoteListenable: widget.marketFeed.watchSymbol(
                            stock.symbol,
                          ),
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
        );
      },
    );

    if (chosen != null && context.mounted) {
      context.read<OrderTicketCubit>().setSymbol(chosen);
    }
  }

  // Executes atomic order submission or marks invalid submit attempted cleanly.
  Future<void> _submitOrder(
    BuildContext context,
    OrderValidationResult validation,
  ) async {
    final cubit = context.read<OrderTicketCubit>();
    if (!validation.isValid) {
      cubit.markSubmitAttempted();
      return;
    }

    final result = await cubit.submitOrder();
    if (!context.mounted) return;

    if (result.isSuccess && result.order != null && result.snapshot != null) {
      final snapshot = result.snapshot!;
      final order = result.order!;
      await SafeNav.pushReplacement<void, void>(
        context,
        // Constructs celebratory confirmation receipt screen.
        (_) => OrderConfirmationScreen(
          order: order,
          updatedHolding: snapshot.holdingFor(order.symbol),
        ),
        verticalReveal: true,
      );
    }
  }

  @override
  // Renders live stock header, Buy/Sell switch, qty input, and live breakdown.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return BlocBuilder<OrderTicketCubit, OrderTicketState>(
      // Rebuilds ticket UI whenever symbol, side, qty, or submission changes.
      builder: (context, state) {
        final stock = StockUniverse.require(state.symbol);
        final isBuy = state.side == OrderSide.buy;
        final sideColor = isBuy ? palette.gain : palette.loss;
        final sideLabel = state.side.localize(l10n);

        return Scaffold(
          appBar: AppBar(
            leading: const AppBackButton(),
            title: Text(l10n.marketOrderTicketTitle),
          ),
          body: SafeArea(
            child: ValueListenableBuilder<PortfolioSnapshot>(
              valueListenable: widget.portfolioRepository.snapshotListenable,
              // Reflects latest wallet balance and shares owned cleanly.
              builder: (context, portfolio, _) {
                final holding = portfolio.holdingFor(state.symbol);
                final heldQty = holding?.quantity ?? 0;

                return Column(
                  children: [
                    InkWell(
                      // Launches 10-stock switcher modal bottom sheet.
                      onTap: () => unawaited(_pickStock(context, state.symbol)),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: palette.divider,
                              width: 0.7,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        stock.symbol,
                                        style: AppTheme.tickerStyle(
                                          context,
                                          fontSize: 22,
                                          letterSpacing: -0.5,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      AppIcon(
                                        HugeIcons.strokeRoundedArrowDown01,
                                        size: 18,
                                        color: palette.textSecondary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    stock.companyName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: palette.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            PriceFlashBadge(
                              quoteListenable: widget.marketFeed.watchSymbol(
                                state.symbol,
                              ),
                              priceFontSize: 19,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                        children: [
                          SlidingSegmentControl<OrderSide>(
                            selectedValue: state.side,
                            height: 44,
                            // Toggles Buy vs Sell order side in OrderTicketCubit.
                            onChanged: (side) =>
                                context.read<OrderTicketCubit>().setSide(side),
                            options: [
                              SegmentOption(
                                value: OrderSide.buy,
                                label: l10n.sideBuy,
                                activeColor: palette.gain,
                                buttonKey: const ValueKey('side_buy_button'),
                              ),
                              SegmentOption(
                                value: OrderSide.sell,
                                label: l10n.sideSell,
                                activeColor: palette.loss,
                                buttonKey: const ValueKey('side_sell_button'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          Text(
                            l10n.quantityMarketOrderLabel,
                            style: AppTheme.eyebrowStyle(context, fontSize: 11),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            key: const ValueKey('order_quantity_field'),
                            controller: _qtyController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            style: AppTheme.tickerStyle(
                              context,
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              tabular: true,
                            ),
                            decoration: InputDecoration(
                              hintText: l10n.quantityInputHint,
                              hintStyle: TextStyle(
                                fontFamily: AppTheme.uiFont,
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                color: palette.textSecondary,
                              ),
                              suffixText: l10n.sharesSuffix,
                              suffixStyle: AppTheme.eyebrowStyle(
                                context,
                                fontSize: 10.5,
                              ),
                            ),
                            // Synchronizes live typed shares with ticket state.
                            onChanged: (value) => context
                                .read<OrderTicketCubit>()
                                .setRawQuantity(value),
                          ),
                          const SizedBox(height: 12),
                          ValueListenableBuilder<StockQuote>(
                            valueListenable: widget.marketFeed.watchSymbol(
                              state.symbol,
                            ),
                            // Computes max affordable/held quick-select quantity.
                            builder: (context, quote, _) {
                              final maxQty = isBuy
                                  ? portfolio.walletBalance.maxWholeUnitsAt(
                                      quote.lastPrice,
                                    )
                                  : heldQty;

                              return Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _QuickQtyPill(
                                    label: '+1',
                                    // Increments quantity by 1 share.
                                    onTap: () => _incrementQuantity(1),
                                  ),
                                  _QuickQtyPill(
                                    label: '+5',
                                    // Increments quantity by 5 shares.
                                    onTap: () => _incrementQuantity(5),
                                  ),
                                  _QuickQtyPill(
                                    label: '+10',
                                    // Increments quantity by 10 shares.
                                    onTap: () => _incrementQuantity(10),
                                  ),
                                  _QuickQtyPill(
                                    label: l10n.maxQtyChip(maxQty),
                                    // Fills the maximum affordable/held quantity.
                                    onTap: maxQty > 0
                                        ? () => _applyQuantityText('$maxQty')
                                        : null,
                                  ),
                                  if (state.rawQuantity.isNotEmpty)
                                    _QuickQtyPill(
                                      label: l10n.clearButton,
                                      // Clears the quantity input box.
                                      onTap: () => _applyQuantityText(''),
                                    ),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          ValueListenableBuilder<StockQuote>(
                            valueListenable: widget.marketFeed.watchSymbol(
                              state.symbol,
                            ),
                            // Computes live order total & inline validation per tick.
                            builder: (context, quote, _) {
                              final validation = OrderValidator.validate(
                                symbol: state.symbol,
                                side: state.side,
                                rawQuantity: state.rawQuantity,
                                liveLtp: quote.lastPrice,
                                walletBalance: portfolio.walletBalance,
                                heldQuantity: heldQty,
                              );

                              final displayFailure =
                                  state.submitFailure ??
                                  ((state.rawQuantity.isNotEmpty ||
                                          state.hasAttemptedSubmit)
                                      ? validation.failure
                                      : null);

                              final projected = validation.projectedOrderValue;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _KeyValueLine(
                                    label: l10n.availableMarginLabel,
                                    value: portfolio.walletBalance.formatInr(),
                                  ),
                                  const Divider(),
                                  _KeyValueLine(
                                    label: l10n.sharesHeldLabel,
                                    value: holding == null
                                        ? l10n.zeroShares
                                        : l10n.sharesAtAvg(
                                            heldQty,
                                            holding.avgCost.formatInr(),
                                          ),
                                  ),
                                  const Divider(),
                                  _KeyValueLine(
                                    label: l10n.liveMarketPriceLabel,
                                    value: quote.lastPrice.formatInr(),
                                  ),
                                  const Divider(),
                                  _KeyValueLine(
                                    label: isBuy
                                        ? l10n.projectedOrderValueLabel
                                        : l10n.projectedProceedsLabel,
                                    value: projected != null
                                        ? projected.formatInr()
                                        : '—',
                                    emphasize: true,
                                  ),
                                  if (displayFailure != null) ...[
                                    const SizedBox(height: 14),
                                    Row(
                                      key: const ValueKey(
                                        'order_validation_error',
                                      ),
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 1,
                                          ),
                                          child: AppIcon(
                                            HugeIcons.strokeRoundedAlertCircle,
                                            size: 16,
                                            color: palette.loss,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            displayFailure.localize(l10n),
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: palette.loss,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    ValueListenableBuilder<StockQuote>(
                      valueListenable: widget.marketFeed.watchSymbol(
                        state.symbol,
                      ),
                      // Keeps submit CTA & projected label aligned with live LTP.
                      builder: (context, quote, _) {
                        final validation = OrderValidator.validate(
                          symbol: state.symbol,
                          side: state.side,
                          rawQuantity: state.rawQuantity,
                          liveLtp: quote.lastPrice,
                          walletBalance: portfolio.walletBalance,
                          heldQuantity: heldQty,
                        );
                        final allowPress =
                            !state.isSubmitting &&
                            (validation.isValid ||
                                state.rawQuantity.trim().isEmpty);

                        return Container(
                          padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: palette.divider,
                                width: 0.7,
                              ),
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
                                disabledBackgroundColor: palette.subtleFill,
                                disabledForegroundColor: palette.textSecondary,
                                shape: const StadiumBorder(),
                              ),
                              // Validates and submits order atomically at LTP.
                              onPressed: allowPress
                                  ? () => unawaited(
                                      _submitOrder(context, validation),
                                    )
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
                                          ? l10n.submitOrderWithSummary(
                                              sideLabel,
                                              validation.parsedQuantity!,
                                              state.symbol,
                                              validation.projectedOrderValue!
                                                  .formatInr(),
                                            )
                                          : l10n.submitOrderPlain(
                                              sideLabel,
                                              state.symbol,
                                            ),
                                      style: AppTheme.tickerStyle(
                                        context,
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.2,
                                        tabular: true,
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

/// Interactive pill chip offering quick share quantity increments.
class _QuickQtyPill extends StatelessWidget {
  const _QuickQtyPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  // Renders rounded fill pill using JetBrainsMono numerical labels.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: palette.subtleFill,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: AppTheme.numericStyle(
            context,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: onTap != null ? palette.textPrimary : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Two-column breakdown row displaying label and rolling numeric value.
class _KeyValueLine extends StatelessWidget {
  const _KeyValueLine({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  // Builds balanced row pairing descriptive label and rolling Odometer value.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: emphasize ? 14 : 13,
              fontWeight: emphasize ? FontWeight.w600 : FontWeight.w400,
              color: emphasize ? palette.textPrimary : palette.textSecondary,
            ),
          ),
          OdometerText(
            text: value,
            style: AppTheme.numericStyle(
              context,
              fontSize: emphasize ? 16.5 : 13.5,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
              color: palette.textPrimary,
            ),
            enabled: palette.odometerEnabled,
          ),
        ],
      ),
    );
  }
}
