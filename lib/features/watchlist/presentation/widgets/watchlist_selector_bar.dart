import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../domain/watchlist/watchlist.dart';
import '../../cubit/watchlist_cubit.dart';
import '../../cubit/watchlist_state.dart';

class WatchlistSelectorBar extends StatelessWidget {
  const WatchlistSelectorBar({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return BlocBuilder<WatchlistCubit, WatchlistState>(
      builder: (context, state) {
        final active = state.activeWatchlist;
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final wl in state.watchlists) ...[
                        _WatchlistPill(
                          watchlist: wl,
                          isSelected: wl.id == active?.id,
                          onTap: () => context
                              .read<WatchlistCubit>()
                              .selectWatchlist(wl.id),
                        ),
                        const SizedBox(width: 8),
                      ],
                      ActionChip(
                        avatar: Icon(
                          Icons.add_rounded,
                          size: 17,
                          color: palette.accent,
                        ),
                        label: const Text('New'),
                        labelStyle: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: palette.accent,
                        ),
                        backgroundColor: palette.elevatedSurface,
                        side: BorderSide(color: palette.border),
                        onPressed: () => showCreateWatchlistDialog(context),
                      ),
                    ],
                  ),
                ),
              ),
              if (active != null) ...[
                const SizedBox(width: 6),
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
                      _showRenameDialog(context, active);
                    } else if (action == 'delete') {
                      _showDeleteDialog(context, active);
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
            ],
          ),
        );
      },
    );
  }

  static Future<void> showCreateWatchlistDialog(BuildContext context) async {
    final cubit = context.read<WatchlistCubit>();
    await _showNameDialog(
      context: context,
      title: 'Create Watchlist',
      confirmLabel: 'Create',
      initialValue: '',
      onSubmit: cubit.createWatchlist,
    );
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    Watchlist watchlist,
  ) async {
    final cubit = context.read<WatchlistCubit>();
    await _showNameDialog(
      context: context,
      title: 'Rename Watchlist',
      confirmLabel: 'Save',
      initialValue: watchlist.name,
      onSubmit: (name) => cubit.renameWatchlist(watchlist.id, name),
    );
  }

  Future<void> _showDeleteDialog(
    BuildContext context,
    Watchlist watchlist,
  ) async {
    final palette = context.palette;
    final cubit = context.read<WatchlistCubit>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Watchlist?'),
        content: Text(
          'Remove "${watchlist.name}" (${watchlist.symbols.length} stocks)? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: palette.loss),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await cubit.deleteWatchlist(watchlist.id);
    }
  }

  static Future<void> _showNameDialog({
    required BuildContext context,
    required String title,
    required String confirmLabel,
    required String initialValue,
    required Future<String?> Function(String name) onSubmit,
  }) async {
    final controller = TextEditingController(text: initialValue);
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          Future<void> submit() async {
            final err = await onSubmit(controller.text);
            if (!ctx.mounted) return;
            if (err != null) {
              setState(() => errorText = err);
            } else {
              Navigator.of(ctx).pop();
            }
          }

          return AlertDialog(
            title: Text(title),
            content: TextField(
              controller: controller,
              autofocus: true,
              maxLength: WatchlistCubit.maxNameLength,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Watchlist name',
                hintText: 'e.g. Momentum Picks',
                errorText: errorText,
              ),
              onChanged: (_) {
                if (errorText != null) {
                  setState(() => errorText = null);
                }
              },
              onSubmitted: (_) => submit(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: submit,
                child: Text(confirmLabel),
              ),
            ],
          );
        },
      ),
    );

    controller.dispose();
  }
}

class _WatchlistPill extends StatelessWidget {
  const _WatchlistPill({
    required this.watchlist,
    required this.isSelected,
    required this.onTap,
  });

  final Watchlist watchlist;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? palette.accent.withValues(alpha: 0.16)
              : palette.elevatedSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? palette.accent : palette.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              watchlist.name,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? palette.accent : palette.textPrimary,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? palette.accent.withValues(alpha: 0.2)
                    : palette.surface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${watchlist.symbols.length}',
                style: AppTheme.numericStyle(
                  context,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? palette.accent : palette.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
