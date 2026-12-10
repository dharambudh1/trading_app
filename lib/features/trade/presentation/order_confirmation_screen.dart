import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/zero21_brand.dart';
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
  // Renders themed hero banner, icon-rich receipt card, and Done navigation CTA.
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
        leading: AppBackButton(
          // Returns safely back to the previous root screen on iOS and Android.
          onPressed: () => SafeNav.pop<void>(context),
        ),
        title: Text(l10n.orderExecutedTitle),
        actions: [
          IconButton(
            tooltip: l10n.closeButtonTooltip,
            // Offers top-right Close control alongside bottom Done CTA.
            onPressed: () => SafeNav.pop<void>(context),
            icon: AppIcon(
              HugeIcons.strokeRoundedCancel01,
              size: 19,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.35),
                            width: 0.9,
                          ),
                        ),
                        child: Column(
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.72, end: 1.0),
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutBack,
                              // Scales check badge smoothly with gentle spring.
                              builder: (context, scale, child) =>
                                  Transform.scale(scale: scale, child: child),
                              child: Container(
                                width: 62,
                                height: 62,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.14),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: accent.withValues(alpha: 0.35),
                                    width: 1,
                                  ),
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
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: palette.gold.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: palette.gold.withValues(alpha: 0.4),
                                  width: 0.7,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Zero21CandleMark(size: 13),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n.executionEngineNote,
                                    style: AppTheme.monoStyle(
                                      context,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: palette.gold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              l10n.orderConfirmedTitle(sideLabel),
                              textAlign: TextAlign.center,
                              style: AppTheme.displayStyle(
                                context,
                                fontSize: 24,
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
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: palette.divider,
                            width: 0.7,
                          ),
                        ),
                        child: Column(
                          children: [
                            _ReceiptRow(
                              icon: HugeIcons.strokeRoundedInvoice01,
                              label: l10n.receiptOrderId,
                              value: order.id,
                            ),
                            const Divider(),
                            _ReceiptRow(
                              icon: isBuy
                                  ? HugeIcons.strokeRoundedArrowUpRight01
                                  : HugeIcons.strokeRoundedArrowDownLeft01,
                              label: l10n.receiptSide,
                              value: sideLabel,
                              valueColor: accent,
                            ),
                            const Divider(),
                            _ReceiptRow(
                              icon: HugeIcons.strokeRoundedTag01,
                              label: l10n.receiptStock,
                              value: order.symbol,
                            ),
                            const Divider(),
                            _ReceiptRow(
                              icon: HugeIcons.strokeRoundedLayers01,
                              label: l10n.receiptQuantity,
                              value: l10n.shareCountLabel(order.quantity),
                            ),
                            const Divider(),
                            _ReceiptRow(
                              icon: HugeIcons.strokeRoundedChartIncrease,
                              label: l10n.receiptExecutionLtp,
                              value: order.executionPrice.formatInr(),
                            ),
                            const Divider(),
                            _ReceiptRow(
                              icon: HugeIcons.strokeRoundedMoney01,
                              label: isBuy
                                  ? l10n.receiptAmountDebited
                                  : l10n.receiptProceedsCredited,
                              value: order.orderValue.formatInr(),
                              valueColor: accent,
                              emphasize: true,
                            ),
                            const Divider(),
                            _ReceiptRow(
                              icon: HugeIcons.strokeRoundedWallet01,
                              label: l10n.receiptWalletAfter,
                              value: order.balanceAfter.formatInr(),
                            ),
                            const Divider(),
                            _ReceiptRow(
                              icon: HugeIcons.strokeRoundedPieChart,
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
                              icon: HugeIcons.strokeRoundedClock01,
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
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  key: const ValueKey('confirmation_done_button'),
                  // Safely pops back to previous root screen without double-pop.
                  onPressed: () => SafeNav.pop<void>(context),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppIcon(
                        HugeIcons.strokeRoundedCheckmarkCircle02,
                        size: 18,
                        color: palette.onAccent,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.doneButton,
                        style: AppTheme.tickerStyle(
                          context,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w600,
                          color: palette.onAccent,
                        ),
                      ),
                    ],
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

/// Hairline-delimited receipt row showing icon, label, and monospace value.
class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasize = false,
  });

  final AppIconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool emphasize;

  @override
  // Renders icon, field label on the left, and tabular monospace value right.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          AppIcon(
            icon,
            size: 16,
            color: emphasize
                ? (valueColor ?? palette.textPrimary)
                : palette.textSecondary,
          ),
          const SizedBox(width: 9),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: emphasize ? FontWeight.w600 : FontWeight.w400,
              color: emphasize ? palette.textPrimary : palette.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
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
