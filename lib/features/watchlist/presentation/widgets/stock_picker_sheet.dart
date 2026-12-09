import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/price_flash_badge.dart';
import '../../../../core/widgets/stock_avatar.dart';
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
    final palette = context.palette;
    final l10n = context.l10n;

    final filtered = StockUniverse.all.where((stock) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      final localizedSector = stock.sector.localize(l10n).toLowerCase();
      return stock.symbol.toLowerCase().contains(q) ||
          stock.companyName.toLowerCase().contains(q) ||
          localizedSector.contains(q);
    }).toList();

    return SafeArea(
      child: DraggableScrollableSheet(
        initialChildSize: 0.82,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        expand: false,
        builder: (context, scrollController) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.stockPickerTitle,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: () => Navigator.of(context).pop(),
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
              const Divider(height: 1),
              Expanded(
                child: BlocBuilder<WatchlistCubit, WatchlistState>(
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
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final stock = filtered[index];
                        final isAdded = selectedSymbols.contains(stock.symbol);

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: StockAvatar(stock: stock, size: 38),
                          onTap: () => context
                              .read<WatchlistCubit>()
                              .toggleStock(widget.watchlistId, stock.symbol),
                          title: Row(
                            children: [
                              Text(
                                stock.symbol,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: palette.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  stock.sector.localize(l10n),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            stock.companyName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: palette.textSecondary,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PriceFlashBadge(
                                quoteListenable:
                                    widget.marketFeed.watchSymbol(stock.symbol),
                                priceFontSize: 13.5,
                                showDayChange: false,
                              ),
                              const SizedBox(width: 10),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 140),
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: isAdded
                                      ? palette.gain.withValues(alpha: 0.16)
                                      : palette.elevatedSurface,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color:
                                        isAdded ? palette.gain : palette.border,
                                  ),
                                ),
                                child: Icon(
                                  isAdded
                                      ? Icons.check_rounded
                                      : Icons.add_rounded,
                                  size: 18,
                                  color: isAdded
                                      ? palette.gain
                                      : palette.textSecondary,
                                ),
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
