import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/constants/stock_universe.dart';
import '../../../core/widgets/empty_state_view.dart';
import '../../../domain/portfolio/order.dart';
import '../../../domain/portfolio/portfolio_repository.dart';
import '../../../domain/portfolio/portfolio_snapshot.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({
    super.key,
    required this.portfolioRepository,
    required this.onOpenTicket,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final PortfolioRepository portfolioRepository;
  final void Function(String symbol) onOpenTicket;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders & Wallet'),
        actions: [
          IconButton(
            tooltip: isDarkMode ? 'Switch to light theme' : 'Switch to dark theme',
            icon: Icon(
              isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
            onPressed: onToggleTheme,
          ),
          TextButton.icon(
            onPressed: () => onOpenTicket(StockUniverse.symbols.first),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('New Order'),
          ),
        ],
      ),
      body: ValueListenableBuilder<PortfolioSnapshot>(
        valueListenable: portfolioRepository.snapshotListenable,
        builder: (context, snapshot, _) {
          return Column(
            children: [
              // Wallet balance banner
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AVAILABLE WALLET BALANCE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                              color: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            snapshot.walletBalance.formatInr(),
                            style: AppTheme.numericStyle(
                              context,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _confirmReset(context),
                      icon: const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Reset'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'EXECUTED ORDERS (${snapshot.orders.length})',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: snapshot.orders.isEmpty
                    ? EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: 'No Orders Placed Yet',
                        subtitle:
                            'Market orders executed from Watchlist, Markets, or Holdings are recorded here and saved across restarts.',
                        actionLabel: 'Place First Order',
                        onAction: () =>
                            onOpenTicket(StockUniverse.symbols.first),
                      )
                    : ListView.separated(
                        itemCount: snapshot.orders.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Demo Account?'),
        content: Text(
          'This restores wallet balance to ${PortfolioSnapshot.defaultInitialBalance.formatInr()} and clears holdings and order history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: palette.loss),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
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
    final isBuy = order.side == OrderSide.buy;
    final sideColor = isBuy ? palette.gain : palette.loss;
    final timeStr = DateFormat('dd MMM, hh:mm:ss a').format(order.executedAt);

    return Material(
      color: palette.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: sideColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: sideColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  order.side.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: sideColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${order.symbol} · ${order.quantity} ${order.quantity == 1 ? 'share' : 'shares'}',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@ ${order.executionPrice.formatInr()} · $timeStr',
                      style: AppTheme.numericStyle(
                        context,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    order.orderValue.formatInr(),
                    style: AppTheme.numericStyle(
                      context,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'EXECUTED',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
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
