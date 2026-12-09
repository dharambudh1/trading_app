import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/preferences_sheet.dart';
import '../../../../domain/market/market_feed.dart';
import '../cubit/holdings_cubit.dart';
import '../cubit/holdings_state.dart';
import 'widgets/holding_row.dart';
import 'widgets/portfolio_summary_card.dart';

class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({
    super.key,
    required this.marketFeed,
    required this.onOpenTicket,
  });

  final MarketFeed marketFeed;
  final void Function(String symbol) onOpenTicket;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final cubit = context.read<HoldingsCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.holdingsTitle),
        actions: [
          TextButton.icon(
            onPressed: () => onOpenTicket(StockUniverse.symbols.first),
            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
            label: Text(l10n.tradeAction),
          ),
          const PreferencesButton(),
        ],
      ),
      body: BlocBuilder<HoldingsCubit, HoldingsState>(
        builder: (context, state) {
          if (state.isEmpty) {
            return EmptyStateView(
              icon: Icons.pie_chart_outline_rounded,
              title: l10n.noHoldingsTitle,
              subtitle: l10n.noHoldingsSubtitle,
              actionLabel: l10n.buyStockCta,
              onAction: () => onOpenTicket(StockUniverse.symbols.first),
            );
          }

          return Column(
            children: [
              PortfolioSummaryCard(
                summaryListenable: cubit.summaryListenable,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  children: [
                    Text(
                      l10n.sortByLabel,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: palette.textSecondary,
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
                                onTap: () => cubit.setSort(field),
                              ),
                              const SizedBox(width: 8),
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
                    (context, index) {
                      final symbol = state.orderedSymbols[index];
                      final holding = state.holdings[symbol]!;
                      return HoldingRow(
                        key: ValueKey('holding_$symbol'),
                        holding: holding,
                        quoteListenable: marketFeed.watchSymbol(symbol),
                        onTap: () => onOpenTicket(symbol),
                      );
                    },
                    childCount: state.orderedSymbols.length,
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
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? palette.accent.withValues(alpha: 0.16)
              : palette.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? palette.accent : palette.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? palette.accent : palette.textSecondary,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 4),
              Icon(
                ascending
                    ? Icons.arrow_upward_rounded
                    : Icons.arrow_downward_rounded,
                size: 14,
                color: palette.accent,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
