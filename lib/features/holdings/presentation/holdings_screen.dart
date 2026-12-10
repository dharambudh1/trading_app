import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/zero21_brand.dart';
import '../../../../domain/market/market_feed.dart';
import '../cubit/holdings_cubit.dart';
import '../cubit/holdings_state.dart';
import 'widgets/holding_row.dart';
import 'widgets/portfolio_summary_card.dart';

/// Displays all held equities with live P&L, exact aggregate header,
/// rank-diffed sorting, and tap-to-trade navigation.
class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({
    super.key,
    required this.marketFeed,
    required this.onOpenTicket,
  });

  final MarketFeed marketFeed;
  final void Function(String symbol) onOpenTicket;

  @override
  // Renders minimalist AppBar, summary header, sort bar, and live holdings list.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final cubit = context.read<HoldingsCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Zero21CandleMark(size: 20),
            const SizedBox(width: 9),
            Text(l10n.holdingsTitle),
          ],
        ),
      ),
      body: BlocBuilder<HoldingsCubit, HoldingsState>(
        // Displays empty state when 0 stocks held or the sorted portfolio view.
        builder: (context, state) {
          if (state.isEmpty) {
            return EmptyStateView(
              icon: HugeIcons.strokeRoundedPieChart,
              title: l10n.noHoldingsTitle,
              subtitle: l10n.noHoldingsSubtitle,
              actionLabel: l10n.buyStockCta,
              // Opens Buy ticket for first stock when portfolio is empty.
              onAction: () => onOpenTicket(StockUniverse.symbols.first),
            );
          }

          return Column(
            children: [
              PortfolioSummaryCard(summaryListenable: cubit.summaryListenable),
              Container(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: palette.divider, width: 0.7),
                  ),
                ),
                child: Row(
                  children: [
                    AppIcon(
                      HugeIcons.strokeRoundedSorting05,
                      size: 14,
                      color: palette.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.sortByLabel,
                      style: AppTheme.eyebrowStyle(
                        context,
                        fontSize: 10.5,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final field in HoldingSortField.values) ...[
                              _SortChip(
                                label: field.localize(l10n),
                                selected: state.sortBy == field,
                                ascending: state.sortAscending,
                                // Applies or flips sort field order cleanly.
                                onTap: () => cubit.setSort(field),
                              ),
                              const SizedBox(width: 6),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.custom(
                  padding: const EdgeInsets.only(
                    bottom: AppTheme.floatingNavClearance,
                  ),
                  childrenDelegate: SliverChildBuilderDelegate(
                    // Builds a keyed HoldingRow subscribed strictly to its stock.
                    (context, index) {
                      final symbol = state.orderedSymbols[index];
                      final holding = state.holdings[symbol]!;
                      return HoldingRow(
                        key: ValueKey('holding_$symbol'),
                        holding: holding,
                        quoteListenable: marketFeed.watchSymbol(symbol),
                        // Opens Buy/Sell ticket pre-filled for this holding.
                        onTap: () => onOpenTicket(symbol),
                      );
                    },
                    childCount: state.orderedSymbols.length,
                    // Preserves element state smoothly across dynamic P&L reorders.
                    findChildIndexCallback: (key) {
                      if (key is ValueKey<String>) {
                        const prefix = 'holding_';
                        if (key.value.startsWith(prefix)) {
                          final sym = key.value.substring(prefix.length);
                          final idx = state.orderedSymbols.indexOf(sym);
                          return idx == -1 ? null : idx;
                        }
                      }
                      return null;
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Interactive sort chip displaying active sort direction cleanly.
class _SortChip extends StatelessWidget {
  const _SortChip({
    required this.label,
    required this.selected,
    required this.ascending,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool ascending;
  final VoidCallback onTap;

  @override
  // Renders SpaceGrotesk label with HugeIcons directional sort arrow.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? palette.subtleFill : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTheme.tickerStyle(
                context,
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: -0.1,
                color: selected ? palette.textPrimary : palette.textSecondary,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 4),
              AppIcon(
                ascending
                    ? HugeIcons.strokeRoundedArrowUp01
                    : HugeIcons.strokeRoundedArrowDown01,
                size: 14,
                color: palette.textPrimary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
