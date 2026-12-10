import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/stock_universe.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/navigation/safe_navigation.dart';
import '../../../../core/widgets/app_bottom_sheet_surface.dart';
import '../../../../core/widgets/app_icon.dart';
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
  // Creates state holding live search filter controller and query text.
  State<StockPickerSheet> createState() => _StockPickerSheetState();
}

class _StockPickerSheetState extends State<StockPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  // Releases the search controller safely on sheet close.
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  // Renders the searchable stock selector inside AppBottomSheetSurface.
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
        // Builds the scrollable picker list and pinned header.
        builder: (context, scrollController) {
          final sheetPalette = context.palette;
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            // Dismisses the keyboard cleanly when tapping outside search field.
            onTap: () => FocusScope.of(context).unfocus(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 12, 8),
                  child: Row(
                    children: [
                      AppIcon(
                        HugeIcons.strokeRoundedBookmarkAdd02,
                        size: 20,
                        color: sheetPalette.textPrimary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.stockPickerTitle,
                          style: AppTheme.displayStyle(
                            context,
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      TextButton(
                        // Dismisses the picker modal sheet cleanly.
                        onPressed: () => SafeNav.pop<void>(context),
                        child: Text(l10n.doneButton),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: TextField(
                    controller: _searchController,
                    keyboardAppearance: Theme.of(context).brightness,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.searchStocksHint,
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(12),
                        child: AppIcon(
                          HugeIcons.strokeRoundedSearch01,
                          size: 19,
                          color: sheetPalette.textSecondary,
                        ),
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              tooltip: l10n.clearButton,
                              // Clears search query immediately on tap.
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: AppIcon(
                                HugeIcons.strokeRoundedCancel01,
                                size: 17,
                                color: sheetPalette.textSecondary,
                              ),
                            )
                          : null,
                      isDense: true,
                    ),
                    // Filters stocks live on query text change.
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
                const Divider(),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(
                                HugeIcons.strokeRoundedSearch01,
                                size: 28,
                                color: sheetPalette.textSecondary,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.noMatchingStocks,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: sheetPalette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      : BlocBuilder<WatchlistCubit, WatchlistState>(
                          // Tracks membership checkmarks across live Watchlist state.
                          builder: (context, state) {
                            final target = state.watchlists
                                // Matches active target watchlist ID.
                                .where((w) => w.id == widget.watchlistId)
                                .toList();
                            final selectedSymbols = target.isEmpty
                                ? const <String>{}
                                : target.first.symbols.toSet();

                            return ListView.separated(
                              controller: scrollController,
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              itemCount: filtered.length,
                              // Draws subtle divider line inset under symbol labels.
                              separatorBuilder: (_, _) =>
                                  const Divider(indent: 16),
                              // Builds each selectable stock tile with live quote.
                              itemBuilder: (context, index) {
                                final stock = filtered[index];
                                final isAdded = selectedSymbols.contains(
                                  stock.symbol,
                                );

                                return ListTile(
                                  tileColor: isAdded
                                      ? sheetPalette.subtleFill.withValues(
                                          alpha: 0.45,
                                        )
                                      : null,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 3,
                                  ),
                                  // Toggles this symbol inside the target watchlist.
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
                                      AppIcon(
                                        isAdded
                                            ? HugeIcons
                                                  .strokeRoundedCheckmarkCircle02
                                            : HugeIcons.strokeRoundedAddCircle,
                                        size: 21,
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
            ),
          );
        },
      ),
    );
  }
}
