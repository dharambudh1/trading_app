import 'dart:convert';

import '../../core/constants/stock_universe.dart';
import '../../core/storage/key_value_store.dart';
import '../../core/storage/storage_keys.dart';
import '../../domain/watchlist/watchlist.dart';
import '../../domain/watchlist/watchlist_repository.dart';

class LocalWatchlistRepository implements WatchlistRepository {
  LocalWatchlistRepository(this._store);

  final KeyValueStore _store;

  // Loads persisted watchlists and falls back to seeded lists if corrupt or missing.
  @override
  WatchlistCollection load() {
    final raw = _store.getString(StorageKeys.watchlists);
    if (raw == null || raw.trim().isEmpty) {
      final seeded = _defaultSeed();
      // Persist seed asynchronously so restarts preserve exact initial IDs.
      // Swallows background seed write failures so initial sync load still succeeds.
      save(seeded).catchError((_) {});
      return seeded;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return _defaultSeed();
      }
      final parsed = WatchlistCollection.fromJson(decoded);
      // Filters out unknown or duplicate symbols while preserving user order.
      final sanitized = parsed.watchlists.map((w) {
        final seen = <String>{};
        final validSymbols = <String>[];
        for (final s in w.symbols) {
          if (StockUniverse.contains(s) && seen.add(s)) {
            validSymbols.add(s);
          }
        }
        return w.copyWith(symbols: validSymbols);
      }).toList();

      String? activeId = parsed.activeWatchlistId;
      if (sanitized.isEmpty) {
        activeId = null;
        // Checks whether the stored active ID still exists in the list.
      } else if (activeId == null || !sanitized.any((w) => w.id == activeId)) {
        activeId = sanitized.first.id;
      }

      return WatchlistCollection(
        watchlists: sanitized,
        activeWatchlistId: activeId,
      );
    } catch (_) {
      return _defaultSeed();
    }
  }

  // Serializes and writes the given WatchlistCollection to KeyValueStore.
  @override
  Future<void> save(WatchlistCollection collection) {
    return _store.setString(
      StorageKeys.watchlists,
      jsonEncode(collection.toJson()),
    );
  }

  // Returns default starter Favourites and Banking watchlists.
  static WatchlistCollection _defaultSeed() {
    const favouritesId = 'wl_favourites';
    const bankingId = 'wl_banking';
    return WatchlistCollection(
      activeWatchlistId: favouritesId,
      watchlists: [
        Watchlist(
          id: favouritesId,
          name: 'Favourites',
          symbols: const ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK'],
        ),
        Watchlist(
          id: bankingId,
          name: 'Banking',
          symbols: const ['HDFCBANK', 'ICICIBANK', 'SBIN', 'AXISBANK'],
        ),
      ],
    );
  }
}
