import 'watchlist.dart';

abstract interface class WatchlistRepository {
  // Loads all persisted watchlists and the currently selected list ID.
  WatchlistCollection load();

  // Persists the updated watchlist collection to local storage.
  Future<void> save(WatchlistCollection collection);
}
