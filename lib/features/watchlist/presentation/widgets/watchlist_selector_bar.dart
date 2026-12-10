import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/l10n/l10n_extensions.dart';
import '../../../../core/navigation/safe_navigation.dart';
import '../../../../domain/watchlist/watchlist.dart';
import '../../cubit/watchlist_cubit.dart';
import '../../cubit/watchlist_state.dart';

class WatchlistSelectorBar extends StatelessWidget {
  const WatchlistSelectorBar({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return BlocBuilder<WatchlistCubit, WatchlistState>(
      builder: (context, state) {
        final active = state.activeWatchlist;
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: palette.divider, width: 0.7),
            ),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                for (final wl in state.watchlists) ...[
                  _WatchlistTab(
                    watchlist: wl,
                    isSelected: wl.id == active?.id,
                    onTap: () =>
                        context.read<WatchlistCubit>().selectWatchlist(wl.id),
                  ),
                  const SizedBox(width: 20),
                ],
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => showCreateWatchlistDialog(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 11,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 16,
                          color: palette.textSecondary,
                        ),
                        const SizedBox(width: 3),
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
        );
      },
    );
  }

  static Future<void> showCreateWatchlistDialog(BuildContext context) async {
    final cubit = context.read<WatchlistCubit>();
    final l10n = context.l10n;
    await SafeNav.showAppDialog<void>(
      context: context,
      builder: (_) => _WatchlistNameDialog(
        title: l10n.createWatchlistDialogTitle,
        confirmLabel: l10n.createButton,
        initialValue: '',
        onSubmit: cubit.createWatchlist,
      ),
    );
  }

  static Future<void> showRenameDialog(
    BuildContext context,
    Watchlist watchlist,
  ) async {
    final cubit = context.read<WatchlistCubit>();
    final l10n = context.l10n;
    await SafeNav.showAppDialog<void>(
      context: context,
      builder: (_) => _WatchlistNameDialog(
        title: l10n.renameWatchlistDialogTitle,
        confirmLabel: l10n.saveButton,
        initialValue: watchlist.name,
        onSubmit: (name) => cubit.renameWatchlist(watchlist.id, name),
      ),
    );
  }

  static Future<void> showDeleteDialog(
    BuildContext context,
    Watchlist watchlist,
  ) async {
    final cubit = context.read<WatchlistCubit>();
    final l10n = context.l10n;

    final confirmed = await SafeNav.showAppDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.deleteWatchlistDialogTitle),
        content: Text(
          l10n.deleteWatchlistDialogBody(
            watchlist.name,
            watchlist.symbols.length,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => SafeNav.pop(ctx, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: ctx.palette.loss,
              foregroundColor: Colors.white,
            ),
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.actionFailedGeneric)),
          );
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
    required this.onSubmit,
  });

  final String title;
  final String confirmLabel;
  final String initialValue;
  final Future<WatchlistNameFailure?> Function(String name) onSubmit;

  @override
  State<_WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  late final TextEditingController _controller;
  WatchlistNameFailure? _failure;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
      await SafeNav.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: WatchlistCubit.maxNameLength,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: l10n.watchlistNameLabel,
          hintText: l10n.watchlistNameHint,
          errorText: _failure?.localize(l10n),
          errorMaxLines: 2,
        ),
        onChanged: (_) {
          if (_failure != null) {
            setState(() => _failure = null);
          }
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => SafeNav.pop(context),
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
  Widget build(BuildContext context) {
    final palette = context.palette;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? palette.textPrimary : Colors.transparent,
              width: 2,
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
