import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/navigation/safe_navigation.dart';
import '../../../../core/widgets/app_bottom_sheet_surface.dart';
import '../../../../core/widgets/price_flash_badge.dart';
import '../../../../domain/market/market_feed.dart';
import '../../cubit/watchlist_cubit.dart';
import '../../cubit/watchlist_state.dart';

/// Modal picker listing all 10 available stocks to add or remove from the
/// active watchlist.
class StockPickerSheet extends StatefulWidget {
  const StockPickerSheet({
    super.key,
    required this.watchlistId,
    required this.marketFeed,
  });

  final String watchlistId;
  final MarketFeed marketFeed;

  @override
  State<StockPickerSheet> createState() => _StockPickerSheetState();
}

class _StockPickerSheetState extends State<StockPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final filtered = StockUniverse.all.where((stock) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      final localizedSector = stock.sector.localize(l10n).toLowerCase();
      return stock.symbol.toLowerCase().contains(q) ||
          stock.companyName.toLowerCase().contains(q) ||
          localizedSector.contains(q);
    }).toList();

    return AppBottomSheetSurface(
      child: DraggableScrollableSheet(
        initialChildSize: 0.82,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        expand: false,
        builder: (context, scrollController) {
          final sheetPalette = context.palette;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.stockPickerTitle,
                        style: AppTheme.displayStyle(
                          context,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => SafeNav.pop(context),
                      child: Text(l10n.doneButton),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: l10n.searchStocksHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              const Divider(),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          l10n.noMatchingStocks,
                          style: TextStyle(
                            fontSize: 14,
                            color: sheetPalette.textSecondary,
                          ),
                        ),
                      )
                    : BlocBuilder<WatchlistCubit, WatchlistState>(
                        builder: (context, state) {
                          final target = state.watchlists
                              .where((w) => w.id == widget.watchlistId)
                              .toList();
                          final selectedSymbols = target.isEmpty
                              ? const <String>{}
                              : target.first.symbols.toSet();

                          return ListView.separated(
                            controller: scrollController,
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const Divider(indent: 16),
                            itemBuilder: (context, index) {
                              final stock = filtered[index];
                              final isAdded =
                                  selectedSymbols.contains(stock.symbol);

                              return ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 3,
                                ),
                                onTap: () => context
                                    .read<WatchlistCubit>()
                                    .toggleStock(
                                      widget.watchlistId,
                                      stock.symbol,
                                    ),
                                title: Text(
                                  stock.symbol,
                                  style: AppTheme.tickerStyle(
                                    context,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text.rich(
                                  TextSpan(
                                    text: stock.companyName,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: sheetPalette.textSecondary,
                                    ),
                                    children: [
                                      TextSpan(
                                        text:
                                            ' · ${stock.sector.localize(l10n)}',
                                        style: AppTheme.monoStyle(
                                          context,
                                          fontSize: 10.5,
                                          letterSpacing: 0.3,
                                          color: sheetPalette.textSecondary
                                              .withValues(alpha: 0.85),
                                        ),
                                      ),
                                    ],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    PriceFlashBadge(
                                      quoteListenable: widget.marketFeed
                                          .watchSymbol(stock.symbol),
                                      priceFontSize: 14,
                                      showDayChange: false,
                                    ),
                                    const SizedBox(width: 12),
                                    Icon(
                                      isAdded
                                          ? Icons.check_circle_rounded
                                          : Icons.add_circle_outline_rounded,
                                      size: 22,
                                      color: isAdded
                                          ? sheetPalette.gain
                                          : sheetPalette.textSecondary,
                                    ),
                                  ],
                                ),
                              );
                            },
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
}
