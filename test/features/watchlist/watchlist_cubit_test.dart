import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/data/watchlist/local_watchlist_repository.dart';
import 'package:trading_app/features/watchlist/cubit/watchlist_cubit.dart';

void main() {
  group('WatchlistCubit & persistence', () {
    late MemoryKeyValueStore store;

    setUp(() {
      store = MemoryKeyValueStore();
    });

    test(
      'seeds default watchlists and validates create/rename/delete',
      () async {
        final cubit = WatchlistCubit(
          repository: LocalWatchlistRepository(store),
        );
        addTearDown(cubit.close);

        expect(cubit.state.watchlists.length, 2);
        expect(cubit.state.activeWatchlist!.name, 'Favourites');

        // Duplicate & blank names blocked
        expect(await cubit.createWatchlist('   '), isNotNull);
        expect(await cubit.createWatchlist('favourites'), isNotNull);

        // Valid creation selects new empty watchlist
        expect(await cubit.createWatchlist('IT Leaders'), isNull);
        expect(cubit.state.watchlists.length, 3);
        expect(cubit.state.activeWatchlist!.name, 'IT Leaders');
        expect(cubit.state.activeWatchlist!.symbols, isEmpty);

        // Rename
        final createdId = cubit.state.activeWatchlist!.id;
        expect(await cubit.renameWatchlist(createdId, 'Tech Watch'), isNull);
        expect(cubit.state.activeWatchlist!.name, 'Tech Watch');

        // Delete switches active safely
        await cubit.deleteWatchlist(createdId);
        expect(cubit.state.watchlists.length, 2);
        expect(cubit.state.activeWatchlist, isNotNull);
      },
    );

    test(
      'persists added, reordered, and removed stocks across restarts',
      () async {
        var cubit = WatchlistCubit(repository: LocalWatchlistRepository(store));

        final wlId = cubit.state.activeWatchlist!.id;
        // Default Favourites: [RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK]
        await cubit.addStock(wlId, 'SBIN');
        await cubit.removeStock(wlId, 'TCS');
        // Now: [RELIANCE, INFY, HDFCBANK, ICICIBANK, SBIN]
        await cubit.reorderStock(wlId, 0, 3);
        // Moved index 0 -> 3 => [INFY, HDFCBANK, ICICIBANK, RELIANCE, SBIN]
        await cubit.close();

        // Simulate app restart with fresh repository + cubit over same store
        cubit = WatchlistCubit(repository: LocalWatchlistRepository(store));
        addTearDown(cubit.close);

        expect(cubit.state.activeWatchlist!.symbols, [
          'INFY',
          'HDFCBANK',
          'ICICIBANK',
          'RELIANCE',
          'SBIN',
        ]);
      },
    );
  });
}
