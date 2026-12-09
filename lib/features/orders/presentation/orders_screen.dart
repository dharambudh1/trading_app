import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/constants/stock_universe.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/preferences_sheet.dart';
import '../../../domain/portfolio/order.dart';
import '../../../domain/portfolio/portfolio_repository.dart';
import '../../../domain/portfolio/portfolio_snapshot.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({
    super.key,
    required this.portfolioRepository,
    required this.onOpenTicket,
  });

  final PortfolioRepository portfolioRepository;
  final void Function(String symbol) onOpenTicket;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ordersTitle),
        actions: [
          TextButton(
            onPressed: () => onOpenTicket(StockUniverse.symbols.first),
            child: Text(l10n.newOrderAction),
          ),
          const PreferencesButton(),
        ],
      ),
      body: ValueListenableBuilder<PortfolioSnapshot>(
        valueListenable: portfolioRepository.snapshotListenable,
        builder: (context, snapshot, _) {
          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: palette.divider, width: 0.7),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.availableWalletBalanceLabel,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            snapshot.walletBalance.formatInr(),
                            style: AppTheme.numericStyle(
                              context,
                              fontSize: 27,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: () => _confirmReset(context),
                      child: Text(l10n.resetButton),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: palette.divider, width: 0.7),
                  ),
                ),
                child: Text(
                  l10n.executedOrdersHeader(snapshot.orders.length),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: palette.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: snapshot.orders.isEmpty
                    ? EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.noOrdersTitle,
                        subtitle: l10n.noOrdersSubtitle,
                        actionLabel: l10n.placeFirstOrderCta,
                        onAction: () =>
                            onOpenTicket(StockUniverse.symbols.first),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(
                          bottom: AppTheme.floatingNavClearance,
                        ),
                        itemCount: snapshot.orders.length,
                        itemBuilder: (context, index) {
                          final order = snapshot.orders[index];
                          return _OrderHistoryTile(
                            order: order,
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

  Future<void> _confirmReset(BuildContext context) async {
    final palette = context.palette;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.resetAccountDialogTitle),
        content: Text(
          l10n.resetAccountDialogBody(
            PortfolioSnapshot.defaultInitialBalance.formatInr(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: palette.loss,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.resetButton),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await portfolioRepository.resetDemoAccount();
    }
  }
}

class _OrderHistoryTile extends StatelessWidget {
  const _OrderHistoryTile({
    required this.order,
    required this.onTap,
  });

  final OrderRecord order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final isBuy = order.side == OrderSide.buy;
    final sideColor = isBuy ? palette.gain : palette.loss;
    final timeStr =
        DateFormat.MMMd(l10n.localeName).add_jms().format(order.executedAt);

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          order.side.localize(l10n),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: sideColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.orderHistoryTitle(order.symbol, order.quantity),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.orderHistoryMeta(
                        order.executionPrice.formatInr(),
                        timeStr,
                      ),
                      style: AppTheme.numericStyle(
                        context,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: palette.textSecondary,
                      ),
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
                  Text(
                    l10n.orderStatusExecuted,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: palette.gain,
                    ),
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
