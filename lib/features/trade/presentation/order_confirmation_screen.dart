import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../domain/portfolio/holding.dart';
import '../../../domain/portfolio/order.dart';

/// Displays celebratory confirmation and itemized receipt after an order executes.
class OrderConfirmationScreen extends StatelessWidget {
  const OrderConfirmationScreen({
    super.key,
    required this.order,
    this.updatedHolding,
  });

  final OrderRecord order;
  final Holding? updatedHolding;

  @override
  // Renders animated confirmation check badge, summary, receipt table, and Done CTA.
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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      Center(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.7, end: 1.0),
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutBack,
                          // Scales check badge smoothly with gentle spring.
                          builder: (context, scale, child) =>
                              Transform.scale(scale: scale, child: child),
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: AppIcon(
                                HugeIcons.strokeRoundedTick02,
                                size: 30,
                                color: accent,
                                strokeWidth: 2.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.orderConfirmedTitle(sideLabel),
                        textAlign: TextAlign.center,
                        style: AppTheme.displayStyle(
                          context,
                          fontSize: 25,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.orderConfirmedSubtitle(
                          order.quantity,
                          order.symbol,
                          order.executionPrice.formatInr(),
                        ),
                        textAlign: TextAlign.center,
                        style: AppTheme.displayStyle(
                          context,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          fontStyle: FontStyle.italic,
                          letterSpacing: 0,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Divider(),
                      _ReceiptRow(label: l10n.receiptOrderId, value: order.id),
                      const Divider(),
                      _ReceiptRow(
                        label: l10n.receiptSide,
                        value: sideLabel,
                        valueColor: accent,
                      ),
                      const Divider(),
                      _ReceiptRow(
                        label: l10n.receiptStock,
                        value: order.symbol,
                      ),
                      const Divider(),
                      _ReceiptRow(
                        label: l10n.receiptQuantity,
                        value: l10n.shareCountLabel(order.quantity),
                      ),
                      const Divider(),
                      _ReceiptRow(
                        label: l10n.receiptExecutionLtp,
                        value: order.executionPrice.formatInr(),
                      ),
                      const Divider(),
                      _ReceiptRow(
                        label: isBuy
                            ? l10n.receiptAmountDebited
                            : l10n.receiptProceedsCredited,
                        value: order.orderValue.formatInr(),
                        emphasize: true,
                      ),
                      const Divider(),
                      _ReceiptRow(
                        label: l10n.receiptWalletAfter,
                        value: order.balanceAfter.formatInr(),
                      ),
                      const Divider(),
                      _ReceiptRow(
                        label: l10n.receiptPositionAfter,
                        value: updatedHolding == null
                            ? l10n.receiptPositionClosed
                            : l10n.sharesAtAvg(
                                updatedHolding!.quantity,
                                updatedHolding!.avgCost.formatInr(),
                              ),
                      ),
                      const Divider(),
                      _ReceiptRow(
                        label: l10n.receiptExecutedAt,
                        value: timestamp,
                      ),
                      const Divider(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  key: const ValueKey('confirmation_done_button'),
                  // Safely pops back to previous root screen without double-pop.
                  onPressed: () => SafeNav.pop<void>(context),
                  child: Text(
                    l10n.doneButton,
                    style: AppTheme.tickerStyle(
                      context,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: palette.onAccent,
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

/// Single hairline-delimited line item in the execution receipt.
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
  // Renders receipt field label on the left and tabular monospace value right.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13.5, color: palette.textSecondary),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTheme.numericStyle(
                context,
                fontSize: emphasize ? 15.5 : 13.5,
                fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
                color: valueColor ?? palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
