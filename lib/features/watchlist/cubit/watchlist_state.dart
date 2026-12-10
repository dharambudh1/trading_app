import 'package:equatable/equatable.dart';

import '../../../domain/watchlist/watchlist.dart';

class WatchlistState extends Equatable {
  WatchlistState({
    required List<Watchlist> watchlists,
    this.activeWatchlistId,
    this.isEditMode = false,
  }) : watchlists = List<Watchlist>.unmodifiable(watchlists);

  final List<Watchlist> watchlists;
  final String? activeWatchlistId;
  final bool isEditMode;

  // Returns the selected Watchlist or falls back to the first available list.
  Watchlist? get activeWatchlist {
    if (watchlists.isEmpty) return null;
    if (activeWatchlistId != null) {
      for (final w in watchlists) {
        if (w.id == activeWatchlistId) return w;
      }
    }
    return watchlists.first;
  }

  // Returns an updated copy of WatchlistState with overridden fields.
  WatchlistState copyWith({
    List<Watchlist>? watchlists,
    String? Function()? activeWatchlistId,
    bool? isEditMode,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      activeWatchlistId: activeWatchlistId != null
          ? activeWatchlistId()
          : this.activeWatchlistId,
      isEditMode: isEditMode ?? this.isEditMode,
    );
  }

  // Returns Equatable properties for WatchlistState comparison.
  @override
  List<Object?> get props => [watchlists, activeWatchlistId, isEditMode];
}
