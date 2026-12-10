import 'dart:async';

import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/constants/stock_universe.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/odometer_text.dart';
import '../../../core/widgets/zero21_brand.dart';
import '../../../domain/portfolio/order.dart';
import '../../../domain/portfolio/portfolio_repository.dart';
import '../../../domain/portfolio/portfolio_snapshot.dart';

/// Persisted wallet balance and executed order log with account reset support.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({
    super.key,
    required this.portfolioRepository,
    required this.onOpenTicket,
  });

  final PortfolioRepository portfolioRepository;
  final void Function(String symbol) onOpenTicket;

  @override
  // Renders minimalist AppBar, wallet balance card, and executed orders list.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Zero21CandleMark(size: 20),
            const SizedBox(width: 9),
            Text(l10n.ordersTitle),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.newOrderAction,
            // Opens Buy/Sell ticket pre-filled for the lead stock.
            onPressed: () => onOpenTicket(StockUniverse.symbols.first),
            icon: const AppIcon(HugeIcons.strokeRoundedAdd01, size: 21),
          ),
        ],
      ),
      body: ValueListenableBuilder<PortfolioSnapshot>(
        valueListenable: portfolioRepository.snapshotListenable,
        // Rebuilds wallet header and past order list cleanly on portfolio edits.
        builder: (context, snapshot, _) {
          return Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: palette.divider, width: 0.7),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: palette.subtleFill,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: AppIcon(
                          HugeIcons.strokeRoundedWallet01,
                          size: 20,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.availableWalletBalanceLabel,
                            style: AppTheme.eyebrowStyle(
                              context,
                              fontSize: 10.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          OdometerText(
                            text: snapshot.walletBalance.formatInr(),
                            style: AppTheme.tickerStyle(
                              context,
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.7,
                              tabular: true,
                            ),
                            enabled: palette.odometerEnabled,
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      // Prompts user confirmation before resetting wallet/history.
                      onPressed: () => unawaited(_confirmReset(context)),
                      icon: AppIcon(
                        HugeIcons.strokeRoundedRefresh,
                        size: 15,
                        color: palette.textPrimary,
                      ),
                      label: Text(l10n.resetButton),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: palette.divider, width: 0.7),
                  ),
                ),
                child: Row(
                  children: [
                    AppIcon(
                      HugeIcons.strokeRoundedInvoice01,
                      size: 14,
                      color: palette.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.executedOrdersHeader(snapshot.orders.length),
                      style: AppTheme.eyebrowStyle(context, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: snapshot.orders.isEmpty
                    ? EmptyStateView(
                        icon: HugeIcons.strokeRoundedInvoice01,
                        title: l10n.noOrdersTitle,
                        subtitle: l10n.noOrdersSubtitle,
                        actionLabel: l10n.placeFirstOrderCta,
                        // Opens Buy ticket when user has no past orders yet.
                        onAction: () =>
                            onOpenTicket(StockUniverse.symbols.first),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(
                          bottom: AppTheme.floatingNavClearance,
                        ),
                        itemCount: snapshot.orders.length,
                        // Renders an order row that opens that stock's ticket.
                        itemBuilder: (context, index) {
                          final order = snapshot.orders[index];
                          return _OrderHistoryTile(
                            order: order,
                            // Opens ticket pre-filled for the tapped order stock.
                            onTap: () => onOpenTicket(order.symbol),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Shows confirmation dialog and safely resets demo balance/orders on confirm.
  Future<void> _confirmReset(BuildContext context) async {
    final l10n = context.l10n;
    final palette = context.palette;

    final confirmed = await SafeNav.showAppDialog<bool>(
      context: context,
      // Builds the reset confirmation AlertDialog with a leading warning icon.
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            AppIcon(
              HugeIcons.strokeRoundedRefresh,
              size: 20,
              color: palette.loss,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.resetAccountDialogTitle)),
          ],
        ),
        content: Text(
          l10n.resetAccountDialogBody(
            PortfolioSnapshot.defaultInitialBalance.formatInr(),
          ),
        ),
        actions: [
          TextButton(
            // Cancels reset dialog cleanly.
            onPressed: () => SafeNav.pop(ctx, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.palette.loss,
              foregroundColor: Colors.white,
            ),
            // Confirms demo account reset.
            onPressed: () => SafeNav.pop(ctx, true),
            child: Text(l10n.resetButton),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await portfolioRepository.resetDemoAccount();
      if (context.mounted) {
        AppFeedback.showSuccess(
          context,
          l10n.accountResetSuccess(
            PortfolioSnapshot.defaultInitialBalance.formatInr(),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        AppFeedback.showError(context, l10n.actionFailedGeneric);
      }
    }
  }
}

/// Hairline-separated row summarizing one executed Buy or Sell order.
class _OrderHistoryTile extends StatelessWidget {
  const _OrderHistoryTile({required this.order, required this.onTap});

  final OrderRecord order;
  final VoidCallback onTap;

  @override
  // Renders side badge icon, symbol/qty, price/time, total, and done badge.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final isBuy = order.side == OrderSide.buy;
    final sideColor = isBuy ? palette.gain : palette.loss;
    final timeStr = DateFormat.MMMd(l10n.localeName)
        .add_jms()
        .format(order.executedAt);

    return Material(
      color: palette.canvas,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: palette.divider, width: 0.7),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: sideColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: AppIcon(
                    isBuy
                        ? HugeIcons.strokeRoundedArrowUpRight01
                        : HugeIcons.strokeRoundedArrowDownLeft01,
                    size: 18,
                    color: sideColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          order.side.localize(l10n),
                          style: AppTheme.eyebrowStyle(
                            context,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: sideColor,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            l10n.orderHistoryTitle(
                              order.symbol,
                              order.quantity,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.tickerStyle(
                              context,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        AppIcon(
                          HugeIcons.strokeRoundedClock01,
                          size: 12,
                          color: palette.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            l10n.orderHistoryMeta(
                              order.executionPrice.formatInr(),
                              timeStr,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.numericStyle(
                              context,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: palette.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    order.orderValue.formatInr(),
                    style: AppTheme.numericStyle(
                      context,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(
                        HugeIcons.strokeRoundedCheckmarkCircle02,
                        size: 12,
                        color: palette.gain,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.orderStatusExecuted,
                        style: AppTheme.eyebrowStyle(
                          context,
                          fontSize: 10,
                          letterSpacing: 0.8,
                          color: palette.gain,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
