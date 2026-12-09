import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../domain/portfolio/holding.dart';
import '../../../domain/portfolio/order.dart';

class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.order,
    this.updatedHolding,
  });

  final OrderRecord order;
  final Holding? updatedHolding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isBuy = order.side == OrderSide.buy;
    final accent = isBuy ? palette.gain : palette.loss;
    final timestamp = DateFormat('dd MMM yyyy, hh:mm:ss a').format(
      order.executedAt,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Executed'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                            border: Border.all(color: accent, width: 1.5),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 38,
                            color: accent,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${order.side.label} Order Confirmed',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${order.quantity} ${order.quantity == 1 ? 'share' : 'shares'} of ${order.symbol} @ ${order.executionPrice.formatInr()}',
                          style: AppTheme.numericStyle(
                            context,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _ReceiptRow(
                                  label: 'Order ID',
                                  value: order.id,
                                ),
                                const Divider(height: 20),
                                _ReceiptRow(
                                  label: 'Side',
                                  value: order.side.label,
                                  valueColor: accent,
                                ),
                                const SizedBox(height: 10),
                                _ReceiptRow(
                                  label: 'Stock',
                                  value: order.symbol,
                                ),
                                const SizedBox(height: 10),
                                _ReceiptRow(
                                  label: 'Quantity',
                                  value:
                                      '${order.quantity} ${order.quantity == 1 ? 'share' : 'shares'}',
                                ),
                                const SizedBox(height: 10),
                                _ReceiptRow(
                                  label: 'Execution LTP',
                                  value: order.executionPrice.formatInr(),
                                ),
                                const SizedBox(height: 10),
                                _ReceiptRow(
                                  label: isBuy
                                      ? 'Amount Debited'
                                      : 'Proceeds Credited',
                                  value: order.orderValue.formatInr(),
                                  emphasize: true,
                                ),
                                const Divider(height: 20),
                                _ReceiptRow(
                                  label: 'Wallet Balance After',
                                  value: order.balanceAfter.formatInr(),
                                ),
                                const SizedBox(height: 10),
                                _ReceiptRow(
                                  label: 'Position After',
                                  value: updatedHolding == null
                                      ? '0 shares (Closed)'
                                      : '${updatedHolding!.quantity} ${updatedHolding!.quantity == 1 ? 'share' : 'shares'} @ Avg ${updatedHolding!.avgCost.formatInr()}',
                                ),
                                const SizedBox(height: 10),
                                _ReceiptRow(
                                  label: 'Executed At',
                                  value: timestamp,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  key: const ValueKey('confirmation_done_button'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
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
            fontSize: 13,
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTheme.numericStyle(
              context,
              fontSize: emphasize ? 15.5 : 13.5,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? palette.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
