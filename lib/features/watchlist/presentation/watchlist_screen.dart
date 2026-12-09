import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../domain/market/market_feed.dart';
import '../cubit/watchlist_cubit.dart';
import '../cubit/watchlist_state.dart';
import 'widgets/stock_picker_sheet.dart';
import 'widgets/watchlist_selector_bar.dart';
import 'widgets/watchlist_stock_row.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({
    super.key,
    required this.marketFeed,
    required this.onOpenTicket,
  });

  final MarketFeed marketFeed;
  final void Function(String symbol) onOpenTicket;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Watchlist'),
        actions: [
          BlocBuilder<WatchlistCubit, WatchlistState>(
            builder: (context, state) {
              final active = state.activeWatchlist;
              if (active == null) return const SizedBox.shrink();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: () => _openStockPicker(context, active.id),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add Stocks'),
                  ),
                  if (active.symbols.isNotEmpty)
                    IconButton(
                      tooltip: state.isEditMode ? 'Done editing' : 'Edit items',
                      icon: Icon(
                        state.isEditMode
                            ? Icons.check_circle_rounded
                            : Icons.tune_rounded,
                        size: 20,
                        color: state.isEditMode
                            ? palette.accent
                            : palette.textSecondary,
                      ),
                      onPressed: () =>
                          context.read<WatchlistCubit>().toggleEditMode(),
                    ),
                  PopupMenuButton<String>(
                    tooltip: 'Watchlist actions',
                    icon: Icon(
                      Icons.more_vert_rounded,
                      size: 20,
                      color: palette.textSecondary,
                    ),
                    onSelected: (action) {
                      if (action == 'rename') {
                        WatchlistSelectorBar.showRenameDialog(context, active);
                      } else if (action == 'delete') {
                        WatchlistSelectorBar.showDeleteDialog(context, active);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'rename',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 10),
                            Text('Rename watchlist'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 18),
                            SizedBox(width: 10),
                            Text('Delete watchlist'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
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
              builder: (context, state) {
                final active = state.activeWatchlist;
                if (active == null) {
                  return EmptyStateView(
                    icon: Icons.bookmark_add_outlined,
                    title: 'No Watchlists Yet',
                    subtitle:
                        'Create a watchlist to organize stocks and monitor live prices.',
                    actionLabel: 'Create Watchlist',
                    onAction: () =>
                        WatchlistSelectorBar.showCreateWatchlistDialog(context),
                  );
                }

                if (active.symbols.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.playlist_add_rounded,
                    title: '"${active.name}" is Empty',
                    subtitle:
                        'Pick from the 10 NSE stocks to track live ticks, reorder rows, and trade with a tap.',
                    actionLabel: 'Add Stocks',
                    onAction: () => _openStockPicker(context, active.id),
                  );
                }

                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 7,
                      ),
                      color: palette.canvas,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'HOLD DRAG HANDLE TO REORDER · SWIPE LEFT TO REMOVE',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.4,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ReorderableListView.builder(
                        buildDefaultDragHandles: false,
                        itemCount: active.symbols.length,
                        onReorderItem: (oldIndex, targetIndex) => context
                            .read<WatchlistCubit>()
                            .reorderStock(active.id, oldIndex, targetIndex),
                        itemBuilder: (context, index) {
                          final symbol = active.symbols[index];
                          final key = ValueKey('${active.id}::$symbol');

                          return Dismissible(
                            key: key,
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: palette.loss,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Remove',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                            onDismissed: (_) => context
                                .read<WatchlistCubit>()
                                .removeStock(active.id, symbol),
                            child: WatchlistStockRow(
                              symbol: symbol,
                              quoteListenable: marketFeed.watchSymbol(symbol),
                              reorderIndex: index,
                              isEditMode: state.isEditMode,
                              onTap: () => onOpenTicket(symbol),
                              onRemove: () => context
                                  .read<WatchlistCubit>()
                                  .removeStock(active.id, symbol),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openStockPicker(BuildContext context, String watchlistId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<WatchlistCubit>(),
        child: StockPickerSheet(
          watchlistId: watchlistId,
          marketFeed: marketFeed,
        ),
      ),
    );
  }
}
