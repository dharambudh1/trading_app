import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/navigation/safe_navigation.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/zero21_brand.dart';
import '../../../../domain/market/market_feed.dart';
import '../cubit/watchlist_cubit.dart';
import '../cubit/watchlist_state.dart';
import 'widgets/stock_picker_sheet.dart';
import 'widgets/watchlist_selector_bar.dart';
import 'widgets/watchlist_stock_row.dart';

/// Minimalist multi-watchlist screen supporting drag sorting, swipe removal,
/// live ticking quotes, and one-tap navigation into Buy/Sell tickets.
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({
    super.key,
    required this.marketFeed,
    required this.onOpenTicket,
  });

  final MarketFeed marketFeed;
  final void Function(String symbol) onOpenTicket;

  @override
  // Builds the clean AppBar, horizontal list strip, and reorderable ticker list.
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
            Text(l10n.watchlistTitle),
          ],
        ),
        actions: [
          BlocBuilder<WatchlistCubit, WatchlistState>(
            // Renders a single uncluttered Add Stock action when a list exists.
            builder: (context, state) {
              final active = state.activeWatchlist;
              if (active == null) return const SizedBox.shrink();
              return IconButton(
                key: const ValueKey('watchlist_add_stocks_button'),
                tooltip: l10n.addStocks,
                // Opens the 10-stock modal picker for the active watchlist.
                onPressed: () => _openStockPicker(context, active.id),
                icon: const AppIcon(HugeIcons.strokeRoundedAdd01, size: 21),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const WatchlistSelectorBar(),
          Expanded(
            child: BlocBuilder<WatchlistCubit, WatchlistState>(
              // Switches cleanly between no-watchlists, empty list, or live rows.
              builder: (context, state) {
                final active = state.activeWatchlist;
                if (active == null) {
                  return EmptyStateView(
                    icon: HugeIcons.strokeRoundedBookmarkAdd02,
                    title: l10n.noWatchlistsTitle,
                    subtitle: l10n.noWatchlistsSubtitle,
                    actionLabel: l10n.createWatchlistCta,
                    // Opens dialog to create the first watchlist.
                    onAction: () =>
                        WatchlistSelectorBar.showCreateWatchlistDialog(context),
                  );
                }

                if (active.symbols.isEmpty) {
                  return EmptyStateView(
                    icon: HugeIcons.strokeRoundedPlaylist01,
                    title: l10n.emptyWatchlistTitle(active.name),
                    subtitle: l10n.emptyWatchlistSubtitle,
                    actionLabel: l10n.addStocks,
                    // Opens modal picker pre-bound to this empty watchlist.
                    onAction: () => _openStockPicker(context, active.id),
                  );
                }

                return ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  padding: const EdgeInsets.only(
                    bottom: AppTheme.floatingNavClearance,
                  ),
                  // Elevates the actively dragged stock row gently.
                  proxyDecorator: (child, index, animation) => Material(
                    color: palette.surface,
                    elevation: 6,
                    child: child,
                  ),
                  itemCount: active.symbols.length,
                  // Persists the reordered index via WatchlistCubit.
                  onReorderItem: (oldIndex, targetIndex) => context
                      .read<WatchlistCubit>()
                      .reorderStock(active.id, oldIndex, targetIndex),
                  // Builds a keyed Dismissible wrapping each WatchlistStockRow.
                  itemBuilder: (context, index) {
                    final symbol = active.symbols[index];
                    final itemKey = ValueKey('${active.id}::$symbol');

                    return Dismissible(
                      key: itemKey,
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: palette.loss,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.removeAction,
                              style: AppTheme.tickerStyle(
                                context,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const AppIcon(
                              HugeIcons.strokeRoundedDelete02,
                              color: Colors.white,
                              size: 19,
                            ),
                          ],
                        ),
                      ),
                      // Deletes the swiped stock from the active watchlist.
                      onDismissed: (_) => context
                          .read<WatchlistCubit>()
                          .removeStock(active.id, symbol),
                      child: WatchlistStockRow(
                        symbol: symbol,
                        quoteListenable: marketFeed.watchSymbol(symbol),
                        reorderIndex: index,
                        isEditMode: state.isEditMode,
                        // Opens Buy/Sell ticket pre-filled for this tapped stock.
                        onTap: () => onOpenTicket(symbol),
                        // Removes stock when delete button is tapped in edit mode.
                        onRemove: () => context
                            .read<WatchlistCubit>()
                            .removeStock(active.id, symbol),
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
  }

  // Launches the 10-stock modal bottom sheet picker cleanly.
  void _openStockPicker(BuildContext context, String watchlistId) {
    unawaited(
      SafeNav.showSheet<void>(
        context: context,
        // Injects WatchlistCubit into the modal bottom sheet subtree.
        builder: (_) => BlocProvider.value(
          value: context.read<WatchlistCubit>(),
          child: StockPickerSheet(
            watchlistId: watchlistId,
            marketFeed: marketFeed,
          ),
        ),
      ),
    );
  }
}
