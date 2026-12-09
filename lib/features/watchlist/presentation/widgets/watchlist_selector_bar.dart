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
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.border)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final wl in state.watchlists) ...[
                  _WatchlistPill(
                    watchlist: wl,
                    isSelected: wl.id == active?.id,
                    onTap: () =>
                        context.read<WatchlistCubit>().selectWatchlist(wl.id),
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
        );
      },
    );
  }

  static Future<void> showCreateWatchlistDialog(BuildContext context) async {
    final cubit = context.read<WatchlistCubit>();
    await showDialog<void>(
      context: context,
      builder: (_) => _WatchlistNameDialog(
        title: 'Create Watchlist',
        confirmLabel: 'Create',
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
    await showDialog<void>(
      context: context,
      builder: (_) => _WatchlistNameDialog(
        title: 'Rename Watchlist',
        confirmLabel: 'Save',
        initialValue: watchlist.name,
        onSubmit: (name) => cubit.renameWatchlist(watchlist.id, name),
      ),
    );
  }

  static Future<void> showDeleteDialog(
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
  final Future<String?> Function(String name) onSubmit;

  @override
  State<_WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  late final TextEditingController _controller;
  String? _errorText;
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
    setState(() => _submitting = true);

    final err = await widget.onSubmit(_controller.text);
    if (!mounted) return;

    if (err != null) {
      setState(() {
        _errorText = err;
        _submitting = false;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: WatchlistCubit.maxNameLength,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Watchlist name',
          hintText: 'e.g. Momentum Picks',
          errorText: _errorText,
          errorMaxLines: 2,
        ),
        onChanged: (_) {
          if (_errorText != null) {
            setState(() => _errorText = null);
          }
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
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
