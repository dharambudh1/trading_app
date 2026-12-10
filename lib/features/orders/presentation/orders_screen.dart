import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/constants/stock_universe.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../core/widgets/odometer_text.dart';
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
                            style: AppTheme.eyebrowStyle(context, fontSize: 10.5),
                          ),
                          const SizedBox(height: 4),
                          OdometerText(
                            text: snapshot.walletBalance.formatInr(),
                            style: AppTheme.tickerStyle(
                              context,
                              fontSize: 29,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.8,
                              tabular: true,
                            ),
                            enabled: palette.odometerEnabled,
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
                  style: AppTheme.eyebrowStyle(context, fontSize: 10.5),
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
    final l10n = context.l10n;
    final confirmed = await SafeNav.showAppDialog<bool>(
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
            onPressed: () => SafeNav.pop(ctx, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.palette.loss,
              foregroundColor: Colors.white,
            ),
            onPressed: () => SafeNav.pop(ctx, true),
            child: Text(l10n.resetButton),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await portfolioRepository.resetDemoAccount();
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.actionFailedGeneric)),
          );
        }
      }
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
                          style: AppTheme.eyebrowStyle(
                            context,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: sideColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.orderHistoryTitle(order.symbol, order.quantity),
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
        ),
      ),
    );
  }
}
