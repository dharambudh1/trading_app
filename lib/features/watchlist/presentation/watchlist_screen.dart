import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/widgets/empty_state_view.dart';
import '../../../../core/widgets/preferences_sheet.dart';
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
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.watchlistTitle),
        actions: [
          BlocBuilder<WatchlistCubit, WatchlistState>(
            builder: (context, state) {
              final active = state.activeWatchlist;
              if (active == null) return const PreferencesButton();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: () => _openStockPicker(context, active.id),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.addStocks),
                  ),
                  if (active.symbols.isNotEmpty)
                    IconButton(
                      tooltip: state.isEditMode
                          ? l10n.doneEditingTooltip
                          : l10n.editItemsTooltip,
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
                    tooltip: l10n.watchlistActionsTooltip,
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
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'rename',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_outlined, size: 18),
                            const SizedBox(width: 10),
                            Text(l10n.renameWatchlist),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline, size: 18),
                            const SizedBox(width: 10),
                            Text(l10n.deleteWatchlist),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const PreferencesButton(),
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
                    title: l10n.noWatchlistsTitle,
                    subtitle: l10n.noWatchlistsSubtitle,
                    actionLabel: l10n.createWatchlistCta,
                    onAction: () =>
                        WatchlistSelectorBar.showCreateWatchlistDialog(context),
                  );
                }

                if (active.symbols.isEmpty) {
                  return EmptyStateView(
                    icon: Icons.playlist_add_rounded,
                    title: l10n.emptyWatchlistTitle(active.name),
                    subtitle: l10n.emptyWatchlistSubtitle,
                    actionLabel: l10n.addStocks,
                    onAction: () => _openStockPicker(context, active.id),
                  );
                }

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                      child: Row(
                        children: [
                          Text(
                            l10n.watchlistReorderHint,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ReorderableListView.builder(
                        buildDefaultDragHandles: false,
                        padding: const EdgeInsets.only(
                          bottom: AppTheme.floatingNavClearance,
                        ),
                        proxyDecorator: (child, index, animation) => Material(
                          color: Colors.transparent,
                          elevation: 8,
                          borderRadius: BorderRadius.circular(16),
                          child: child,
                        ),
                        itemCount: active.symbols.length,
                        onReorderItem: (oldIndex, targetIndex) => context
                            .read<WatchlistCubit>()
                            .reorderStock(active.id, oldIndex, targetIndex),
                        itemBuilder: (context, index) {
                          final symbol = active.symbols[index];
                          final itemKey = ValueKey('${active.id}::$symbol');

                          return Padding(
                            key: itemKey,
                            padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Dismissible(
                                key: ValueKey('dismiss_${active.id}::$symbol'),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  decoration: BoxDecoration(
                                    color: palette.loss,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        l10n.removeAction,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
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
                              ),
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
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
