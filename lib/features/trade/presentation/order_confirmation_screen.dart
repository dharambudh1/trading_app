import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/widgets/app_card.dart';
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
    final l10n = context.l10n;
    final isBuy = order.side == OrderSide.buy;
    final accent = isBuy ? palette.gain : palette.loss;
    final sideLabel = order.side.localize(l10n);
    final timestamp = DateFormat.yMMMd(l10n.localeName)
        .add_jms()
        .format(order.executedAt);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orderExecutedTitle),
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
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.6, end: 1.0),
                          duration: const Duration(milliseconds: 340),
                          curve: Curves.elasticOut,
                          builder: (context, scale, child) => Transform.scale(
                            scale: scale,
                            child: child,
                          ),
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  accent.withValues(alpha: 0.25),
                                  accent.withValues(alpha: 0.08),
                                ],
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(color: accent, width: 1.8),
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              size: 40,
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.orderConfirmedTitle(sideLabel),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.orderConfirmedSubtitle(
                            order.quantity,
                            order.symbol,
                            order.executionPrice.formatInr(),
                          ),
                          style: AppTheme.numericStyle(
                            context,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        AppCard(
                          padding: const EdgeInsets.all(18),
                          borderRadius: 18,
                          child: Column(
                            children: [
                              _ReceiptRow(
                                label: l10n.receiptOrderId,
                                value: order.id,
                              ),
                              const Divider(height: 20),
                              _ReceiptRow(
                                label: l10n.receiptSide,
                                value: sideLabel,
                                valueColor: accent,
                              ),
                              const SizedBox(height: 10),
                              _ReceiptRow(
                                label: l10n.receiptStock,
                                value: order.symbol,
                              ),
                              const SizedBox(height: 10),
                              _ReceiptRow(
                                label: l10n.receiptQuantity,
                                value: l10n.shareCountLabel(order.quantity),
                              ),
                              const SizedBox(height: 10),
                              _ReceiptRow(
                                label: l10n.receiptExecutionLtp,
                                value: order.executionPrice.formatInr(),
                              ),
                              const SizedBox(height: 10),
                              _ReceiptRow(
                                label: isBuy
                                    ? l10n.receiptAmountDebited
                                    : l10n.receiptProceedsCredited,
                                value: order.orderValue.formatInr(),
                                emphasize: true,
                              ),
                              const Divider(height: 20),
                              _ReceiptRow(
                                label: l10n.receiptWalletAfter,
                                value: order.balanceAfter.formatInr(),
                              ),
                              const SizedBox(height: 10),
                              _ReceiptRow(
                                label: l10n.receiptPositionAfter,
                                value: updatedHolding == null
                                    ? l10n.receiptPositionClosed
                                    : l10n.sharesAtAvg(
                                        updatedHolding!.quantity,
                                        updatedHolding!.avgCost.formatInr(),
                                      ),
                              ),
                              const SizedBox(height: 10),
                              _ReceiptRow(
                                label: l10n.receiptExecutedAt,
                                value: timestamp,
                              ),
                            ],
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
                height: 52,
                child: FilledButton(
                  key: const ValueKey('confirmation_done_button'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    l10n.doneButton,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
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
              fontSize: emphasize ? 16 : 13.5,
              fontWeight: emphasize ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? palette.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
