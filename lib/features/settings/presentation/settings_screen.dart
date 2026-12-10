import 'dart:async';

import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/navigation/safe_navigation.dart';
import '../../../core/widgets/app_feedback.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/preferences_sheet.dart';
import '../../../core/widgets/zero21_brand.dart';
import '../../../domain/market/market_feed.dart';
import '../../../domain/portfolio/portfolio_repository.dart';
import '../../../domain/portfolio/portfolio_snapshot.dart';

/// Dedicated fifth-tab Settings screen styled cleanly with 021.trade identity,
/// high-contrast readable typography, account overview, and preferences.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.portfolioRepository,
    required this.marketFeed,
  });

  final PortfolioRepository portfolioRepository;
  final MarketFeed marketFeed;

  @override
  // Renders 021 Trade brand banner, live account card, preferences, and info.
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
            Text(l10n.preferencesTitle),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          16,
          8,
          16,
          AppTheme.floatingNavClearance + 42,
        ),
        children: [
          _BrandBannerCard(palette: palette),
          const SizedBox(height: 20),
          _SectionLabel(
            icon: HugeIcons.strokeRoundedUserCircle,
            label: l10n.accountSectionLabel,
          ),
          const SizedBox(height: 10),
          _AccountOverviewCard(
            portfolioRepository: portfolioRepository,
            marketFeed: marketFeed,
            // Prompts user and resets account safely.
            onResetTap: () => unawaited(_confirmReset(context)),
          ),
          const SizedBox(height: 22),
          _SectionLabel(
            icon: HugeIcons.strokeRoundedSettings02,
            label: l10n.appPreferencesLabel,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.divider, width: 0.8),
            ),
            child: const PreferencesControls(),
          ),
          const SizedBox(height: 22),
          _SectionLabel(
            icon: HugeIcons.strokeRoundedInformationCircle,
            label: l10n.appInfoLabel,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: palette.divider, width: 0.8),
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

/// Official 021 Trade brand showcase card featuring bundled logo and philosophy.
class _BrandBannerCard extends StatelessWidget {
  const _BrandBannerCard({required this.palette});

  final TradingPalette palette;

  @override
  // Renders the 021 Trade emblem, tagline, and clarity subtitle cleanly.
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: palette.gold.withValues(alpha: 0.45),
          width: 0.9,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: palette.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: palette.divider, width: 0.8),
            ),
            child: const Zero21LogoAsset(size: 56),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.brandWordmark,
                  style: AppTheme.monoStyle(
                    context,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: palette.gold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.brandPhilosophyTagline,
                  style: AppTheme.tickerStyle(
                    context,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.brandPhilosophySubtitle,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// High-contrast uppercase section label paired with a gold-tinted HugeIcon.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.icon, required this.label});

  final AppIconData icon;
  final String label;

  @override
  // Renders legible section icon and crisp label.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        children: [
          AppIcon(icon, size: 15, color: palette.gold),
          const SizedBox(width: 7),
          Text(
            label,
            style: AppTheme.eyebrowStyle(
              context,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Live card summarizing wallet balance, holdings count, orders, and feed speed.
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
        border: Border.all(color: palette.divider, width: 0.8),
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
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: palette.gold.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: palette.gold.withValues(alpha: 0.35),
                        width: 0.8,
                      ),
                    ),
                    child: Center(
                      child: AppIcon(
                        HugeIcons.strokeRoundedShield01,
                        size: 21,
                        color: palette.gold,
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
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.demoAccountSubtitle,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onResetTap,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: AppIcon(
                      HugeIcons.strokeRoundedRefresh,
                      size: 15,
                      color: palette.textPrimary,
                    ),
                    label: Text(
                      l10n.resetButton,
                      style: AppTheme.tickerStyle(
                        context,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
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

/// Hairline-separated key/value metadata row with crisp accessible contrast.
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
  // Renders icon, high-contrast label, and tabular right-aligned value.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          AppIcon(icon, size: 18, color: palette.textSecondary),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: palette.textSecondary,
            ),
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
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: valueColor ?? palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
