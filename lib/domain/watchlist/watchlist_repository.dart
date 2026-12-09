import 'watchlist.dart';

abstract interface class WatchlistRepository {
  WatchlistCollection load();
  Future<void> save(WatchlistCollection collection);
}
