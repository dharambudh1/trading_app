import 'dart:async';

import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/preferences_sheet.dart';
import '../../../domain/market/market_feed.dart';
import '../../../domain/portfolio/portfolio_repository.dart';
import '../../../domain/portfolio/portfolio_snapshot.dart';

/// Dedicated fifth-tab Settings screen displaying paper-trading account summary,
/// visual/language preferences, and platform/storage information.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.portfolioRepository,
    required this.marketFeed,
  });

  final PortfolioRepository portfolioRepository;
  final MarketFeed marketFeed;

  @override
  // Renders the minimalist Settings view matching the terminal aesthetic.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.preferencesTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          16,
          8,
          16,
          AppTheme.floatingNavClearance + 16,
        ),
        children: [
          _SectionLabel(
            icon: HugeIcons.strokeRoundedUserCircle,
            label: l10n.accountSectionLabel,
          ),
          const SizedBox(height: 8),
          _AccountOverviewCard(
            portfolioRepository: portfolioRepository,
            marketFeed: marketFeed,
            // Prompts user and resets paper trading account cleanly.
            onResetTap: () => unawaited(_confirmReset(context)),
          ),
          const SizedBox(height: 22),
          _SectionLabel(
            icon: HugeIcons.strokeRoundedSettings02,
            label: l10n.appPreferencesLabel,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.divider, width: 0.7),
            ),
            child: const PreferencesControls(),
          ),
          const SizedBox(height: 22),
          _SectionLabel(
            icon: HugeIcons.strokeRoundedInformationCircle,
            label: l10n.appInfoLabel,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.divider, width: 0.7),
            ),
            child: Column(
              children: [
                _InfoRow(
                  icon: HugeIcons.strokeRoundedDatabase,
                  label: l10n.storageStatusLabel,
                  value: l10n.storageStatusValue,
                ),
                const Divider(),
                _InfoRow(
                  icon: HugeIcons.strokeRoundedArrowLeftRight,
                  label: l10n.navigationPlatformLabel,
                  value: l10n.navigationPlatformValue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Confirms account reset via dialog and shows icon-badged feedback.
  Future<void> _confirmReset(BuildContext context) async {
    final l10n = context.l10n;
    final palette = context.palette;

    final confirmed = await SafeNav.showAppDialog<bool>(
      context: context,
      // Renders themed reset confirmation AlertDialog with leading icon.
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
            // Confirms reset to default balance.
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

/// Small uppercase section label with leading HugeIcon.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.label});

  final AppIconData icon;
  final String label;

  @override
  // Renders icon and monospace eyebrow text cleanly.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: [
          AppIcon(icon, size: 14, color: palette.textSecondary),
          const SizedBox(width: 6),
          Text(label, style: AppTheme.eyebrowStyle(context, fontSize: 11)),
        ],
      ),
    );
  }
}

/// Live card summarizing paper-trading wallet, holdings count, orders, and feed.
class _AccountOverviewCard extends StatelessWidget {
  const _AccountOverviewCard({
    required this.portfolioRepository,
    required this.marketFeed,
    required this.onResetTap,
  });

  final PortfolioRepository portfolioRepository;
  final MarketFeed marketFeed;
  final VoidCallback onResetTap;

  @override
  // Listens to portfolio and market feed updates for real-time account status.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.divider, width: 0.7),
      ),
      child: ValueListenableBuilder<PortfolioSnapshot>(
        valueListenable: portfolioRepository.snapshotListenable,
        // Updates balance, holdings, and orders counts whenever trades settle.
        builder: (context, snapshot, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: palette.gain.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: AppIcon(
                        HugeIcons.strokeRoundedShield01,
                        size: 21,
                        color: palette.gain,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.demoAccountTitle,
                          style: AppTheme.tickerStyle(
                            context,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.demoAccountSubtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.resetButton,
                    onPressed: onResetTap,
                    icon: AppIcon(
                      HugeIcons.strokeRoundedRefresh,
                      size: 18,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(),
              _InfoRow(
                icon: HugeIcons.strokeRoundedWallet01,
                label: l10n.availableMarginLabel,
                value: snapshot.walletBalance.formatInr(),
                valueColor: palette.gain,
              ),
              const Divider(),
              _InfoRow(
                icon: HugeIcons.strokeRoundedPieChart,
                label: l10n.holdingsCountLabel,
                value: l10n.holdingsCountValue(snapshot.holdings.length),
              ),
              const Divider(),
              _InfoRow(
                icon: HugeIcons.strokeRoundedInvoice01,
                label: l10n.ordersCountLabel,
                value: l10n.ordersCountValue(snapshot.orders.length),
              ),
              const Divider(),
              ValueListenableBuilder<FeedMetrics>(
                valueListenable: marketFeed.metricsListenable,
                // Displays live feed speed status right inside the account block.
                builder: (context, metrics, _) {
                  final feedText = metrics.config.isPaused
                      ? l10n.feedPaused
                      : l10n.feedLiveStatus(metrics.actualTicksPerSecond);
                  return _InfoRow(
                    icon: HugeIcons.strokeRoundedActivity01,
                    label: l10n.marketUniverseLabel,
                    value: '${l10n.marketUniverseValue} · $feedText',
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Hairline-separated key/value metadata row with a leading HugeIcon.
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final AppIconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  // Renders icon, descriptive label, and tabular right-aligned value.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          AppIcon(icon, size: 17, color: palette.textSecondary),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(fontSize: 13, color: palette.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.numericStyle(
                context,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: valueColor ?? palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
