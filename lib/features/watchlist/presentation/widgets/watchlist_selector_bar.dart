import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/navigation/safe_navigation.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../domain/watchlist/watchlist.dart';
import '../../cubit/watchlist_cubit.dart';
import '../../cubit/watchlist_state.dart';

/// Clean horizontal watchlist switcher with inline New action and list options
/// tucked at the trailing edge so the top AppBar remains uncluttered.
class WatchlistSelectorBar extends StatelessWidget {
  const WatchlistSelectorBar({super.key});

  @override
  // Renders underlined tabs alongside the contextual active-list menu or Done pill.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return BlocBuilder<WatchlistCubit, WatchlistState>(
      // Rebuilds tab underline, counts, and Done/More control cleanly.
      builder: (context, state) {
        final active = state.activeWatchlist;

        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: palette.divider, width: 0.7),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  child: Row(
                    children: [
                      for (final wl in state.watchlists) ...[
                        _WatchlistTab(
                          watchlist: wl,
                          isSelected: wl.id == active?.id,
                          // Switches active watchlist on tap.
                          onTap: () => context
                              .read<WatchlistCubit>()
                              .selectWatchlist(wl.id),
                        ),
                        const SizedBox(width: 20),
                      ],
                      InkWell(
                        borderRadius: BorderRadius.circular(8),
                        // Opens dialog to create a new empty watchlist.
                        onTap: () => showCreateWatchlistDialog(context),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 11,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(
                                HugeIcons.strokeRoundedAdd01,
                                size: 14,
                                color: palette.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l10n.newWatchlist,
                                style: AppTheme.monoStyle(
                                  context,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (active != null && state.isEditMode)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    // Exits remove-stocks edit mode cleanly.
                    onPressed: () =>
                        context.read<WatchlistCubit>().toggleEditMode(),
                    child: Text(
                      l10n.doneEditingTooltip,
                      style: AppTheme.tickerStyle(
                        context,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.gain,
                      ),
                    ),
                  ),
                )
              else if (active != null)
                PopupMenuButton<String>(
                  tooltip: l10n.watchlistActionsTooltip,
                  padding: EdgeInsets.zero,
                  icon: AppIcon(
                    HugeIcons.strokeRoundedMoreHorizontal,
                    size: 19,
                    color: palette.textSecondary,
                  ),
                  // Routes popup menu actions for editing, renaming, or deleting.
                  onSelected: (action) {
                    if (action == 'edit') {
                      context.read<WatchlistCubit>().toggleEditMode();
                    } else if (action == 'rename') {
                      unawaited(showRenameDialog(context, active));
                    } else if (action == 'delete') {
                      unawaited(showDeleteDialog(context, active));
                    }
                  },
                  // Builds list-scoped popup menu items.
                  itemBuilder: (_) => [
                    if (active.symbols.isNotEmpty)
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const AppIcon(
                              HugeIcons.strokeRoundedSlidersHorizontal,
                              size: 17,
                            ),
                            const SizedBox(width: 10),
                            Text(l10n.editItemsTooltip),
                          ],
                        ),
                      ),
                    PopupMenuItem(
                      value: 'rename',
                      child: Row(
                        children: [
                          const AppIcon(
                            HugeIcons.strokeRoundedPencilEdit02,
                            size: 17,
                          ),
                          const SizedBox(width: 10),
                          Text(l10n.renameWatchlist),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          const AppIcon(
                            HugeIcons.strokeRoundedDelete02,
                            size: 17,
                          ),
                          const SizedBox(width: 10),
                          Text(l10n.deleteWatchlist),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  /// Opens the dialog to create a new watchlist cleanly.
  static Future<void> showCreateWatchlistDialog(BuildContext context) async {
    final cubit = context.read<WatchlistCubit>();
    final l10n = context.l10n;
    await SafeNav.showAppDialog<void>(
      context: context,
      // Renders the name input dialog bound to createWatchlist.
      builder: (_) => _WatchlistNameDialog(
        title: l10n.createWatchlistDialogTitle,
        confirmLabel: l10n.createButton,
        initialValue: '',
        icon: HugeIcons.strokeRoundedBookmarkAdd02,
        onSubmit: cubit.createWatchlist,
      ),
    );
  }

  /// Opens the dialog to rename [watchlist] cleanly.
  static Future<void> showRenameDialog(
    BuildContext context,
    Watchlist watchlist,
  ) async {
    final cubit = context.read<WatchlistCubit>();
    final l10n = context.l10n;
    await SafeNav.showAppDialog<void>(
      context: context,
      // Renders the name input dialog bound to renameWatchlist.
      builder: (_) => _WatchlistNameDialog(
        title: l10n.renameWatchlistDialogTitle,
        confirmLabel: l10n.saveButton,
        initialValue: watchlist.name,
        icon: HugeIcons.strokeRoundedPencilEdit02,
        // Delegates rename validation and saving to WatchlistCubit.
        onSubmit: (name) => cubit.renameWatchlist(watchlist.id, name),
      ),
    );
  }

  /// Asks confirmation before deleting [watchlist] cleanly.
  static Future<void> showDeleteDialog(
    BuildContext context,
    Watchlist watchlist,
  ) async {
    final cubit = context.read<WatchlistCubit>();
    final l10n = context.l10n;

    final confirmed = await SafeNav.showAppDialog<bool>(
      context: context,
      // Builds the delete confirmation AlertDialog with leading delete icon.
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            AppIcon(
              HugeIcons.strokeRoundedDelete02,
              size: 20,
              color: ctx.palette.loss,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(l10n.deleteWatchlistDialogTitle)),
          ],
        ),
        content: Text(
          l10n.deleteWatchlistDialogBody(
            watchlist.name,
            watchlist.symbols.length,
          ),
        ),
        actions: [
          TextButton(
            // Dismisses dialog without deleting.
            onPressed: () => SafeNav.pop(ctx, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.palette.loss,
              foregroundColor: Colors.white,
            ),
            // Confirms watchlist deletion.
            onPressed: () => SafeNav.pop(ctx, true),
            child: Text(l10n.deleteButton),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await cubit.deleteWatchlist(watchlist.id);
      } catch (_) {
        if (context.mounted) {
          AppFeedback.showError(context, l10n.actionFailedGeneric);
        }
      }
    }
  }
}

/// Owns its [TextEditingController] lifecycle inside [State] so it is disposed
/// only after the dialog exit transition fully unmounts.
class _WatchlistNameDialog extends StatefulWidget {
  const _WatchlistNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.initialValue,
    required this.icon,
    required this.onSubmit,
  });

  final String title;
  final String confirmLabel;
  final String initialValue;
  final AppIconData icon;
  final Future<WatchlistNameFailure?> Function(String name) onSubmit;

  @override
  // Creates dialog state managing name input validation and submission lock.
  State<_WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  late final TextEditingController _controller;
  WatchlistNameFailure? _failure;
  bool _submitting = false;

  @override
  // Seeds the text controller with the initial watchlist name.
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  // Disposes the controller safely after dialog dismissal completes.
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Validates and submits the watchlist name while guarding against double taps.
  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _failure = null;
    });

    WatchlistNameFailure? failure;
    try {
      failure = await widget.onSubmit(_controller.text);
    } catch (_) {
      failure = const WatchlistNameFailure(WatchlistNameCode.saveFailed);
    }

    if (!mounted) return;

    if (failure != null) {
      setState(() {
        _failure = failure;
        _submitting = false;
      });
    } else {
      await SafeNav.pop<void>(context);
    }
  }

  @override
  // Builds the AlertDialog with inline localized validation feedback.
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Row(
        children: [
          AppIcon(widget.icon, size: 20, color: context.palette.textPrimary),
          const SizedBox(width: 10),
          Expanded(child: Text(widget.title)),
        ],
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardAppearance: Theme.of(context).brightness,
        maxLength: WatchlistCubit.maxNameLength,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: l10n.watchlistNameLabel,
          hintText: l10n.watchlistNameHint,
          errorText: _failure?.localize(l10n),
          errorMaxLines: 2,
        ),
        // Clears stale inline error when user modifies text.
        onChanged: (_) {
          if (_failure != null) {
            setState(() => _failure = null);
          }
        },
        // Submits dialog cleanly via keyboard done button.
        onSubmitted: (_) => unawaited(_submit()),
      ),
      actions: [
        TextButton(
          // Cancels dialog when not currently persisting.
          onPressed: _submitting ? null : () => SafeNav.pop<void>(context),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

/// Editorial underlined tab representing a single user watchlist.
class _WatchlistTab extends StatelessWidget {
  const _WatchlistTab({
    required this.watchlist,
    required this.isSelected,
    required this.onTap,
  });

  final Watchlist watchlist;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  // Renders tab name in SpaceGrotesk paired with JetBrainsMono stock count.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? palette.gold : Colors.transparent,
              width: 2.2,
            ),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              watchlist.name,
              style: AppTheme.tickerStyle(
                context,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: -0.2,
                color: isSelected ? palette.textPrimary : palette.textSecondary,
              ),
            ),
            const SizedBox(width: 5),
            Text(
              '${watchlist.symbols.length}',
              style: AppTheme.numericStyle(
                context,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
