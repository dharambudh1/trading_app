import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/stock_universe.dart';
import '../../../domain/watchlist/watchlist.dart';
import '../../../domain/watchlist/watchlist_repository.dart';
import 'watchlist_state.dart';

class WatchlistCubit extends Cubit<WatchlistState> {
  WatchlistCubit({
    required WatchlistRepository repository,
    Uuid? uuid,
  })  : _repository = repository,
        _uuid = uuid ?? const Uuid(),
        super(_loadInitial(repository));

  static const int maxNameLength = 28;

  final WatchlistRepository _repository;
  final Uuid _uuid;

  static WatchlistState _loadInitial(WatchlistRepository repository) {
    final loaded = repository.load();
    return WatchlistState(
      watchlists: loaded.watchlists,
      activeWatchlistId: loaded.activeWatchlistId,
    );
  }

  void selectWatchlist(String id) {
    if (state.activeWatchlistId == id) return;
    if (!state.watchlists.any((w) => w.id == id)) return;

    final next = state.copyWith(
      activeWatchlistId: () => id,
      isEditMode: false,
    );
    emit(next);
    _persist(next);
  }

  void toggleEditMode() {
    emit(state.copyWith(isEditMode: !state.isEditMode));
  }

  String? validateName(String rawName, {String? excludingId}) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) {
      return 'Watchlist name cannot be empty.';
    }
    if (trimmed.length > maxNameLength) {
      return 'Name must be at most $maxNameLength characters.';
    }
    final normalized = trimmed.toLowerCase();
    final duplicate = state.watchlists.any(
      (w) => w.id != excludingId && w.name.trim().toLowerCase() == normalized,
    );
    if (duplicate) {
      return 'A watchlist named "$trimmed" already exists.';
    }
    return null;
  }

  /// Creates a new empty watchlist and switches to it.
  /// Returns an inline validation error string if invalid, otherwise `null`.
  Future<String?> createWatchlist(String rawName) async {
    final error = validateName(rawName);
    if (error != null) return error;

    final created = Watchlist(
      id: 'wl_${_uuid.v4()}',
      name: rawName.trim(),
      symbols: const [],
    );

    final next = state.copyWith(
      watchlists: [...state.watchlists, created],
      activeWatchlistId: () => created.id,
      isEditMode: false,
    );
    emit(next);
    await _persist(next);
    return null;
  }

  /// Renames the watchlist matching [id]. Returns validation error or `null`.
  Future<String?> renameWatchlist(String id, String rawName) async {
    final error = validateName(rawName, excludingId: id);
    if (error != null) return error;

    final trimmed = rawName.trim();
    final updated = [
      for (final w in state.watchlists)
        if (w.id == id) w.copyWith(name: trimmed) else w,
    ];
    final next = state.copyWith(watchlists: updated);
    emit(next);
    await _persist(next);
    return null;
  }

  Future<void> deleteWatchlist(String id) async {
    final index = state.watchlists.indexWhere((w) => w.id == id);
    if (index == -1) return;

    final updated = List<Watchlist>.from(state.watchlists)..removeAt(index);
    String? nextActive = state.activeWatchlistId;
    if (nextActive == id) {
      if (updated.isEmpty) {
        nextActive = null;
      } else {
        final fallbackIndex = index < updated.length ? index : updated.length - 1;
        nextActive = updated[fallbackIndex].id;
      }
    }

    final next = state.copyWith(
      watchlists: updated,
      activeWatchlistId: () => nextActive,
      isEditMode: false,
    );
    emit(next);
    await _persist(next);
  }

  Future<void> addStock(String watchlistId, String symbol) async {
    if (!StockUniverse.contains(symbol)) return;
    final updated = [
      for (final w in state.watchlists)
        if (w.id == watchlistId && !w.symbols.contains(symbol))
          w.copyWith(symbols: [...w.symbols, symbol])
        else
          w,
    ];
    final next = state.copyWith(watchlists: updated);
    emit(next);
    await _persist(next);
  }

  Future<void> removeStock(String watchlistId, String symbol) async {
    final updated = [
      for (final w in state.watchlists)
        if (w.id == watchlistId)
          w.copyWith(
            symbols: w.symbols.where((s) => s != symbol).toList(),
          )
        else
          w,
    ];
    final next = state.copyWith(watchlists: updated);
    emit(next);
    await _persist(next);
  }

  Watchlist? _findWatchlist(String id) {
    for (final w in state.watchlists) {
      if (w.id == id) return w;
    }
    return null;
  }

  Future<void> toggleStock(String watchlistId, String symbol) async {
    final target = _findWatchlist(watchlistId);
    if (target == null) return;
    if (target.symbols.contains(symbol)) {
      await removeStock(watchlistId, symbol);
    } else {
      await addStock(watchlistId, symbol);
    }
  }

  Future<void> reorderStock(
    String watchlistId,
    int oldIndex,
    int targetIndex,
  ) async {
    final target = _findWatchlist(watchlistId);
    if (target == null || target.symbols.length < 2) return;
    if (oldIndex < 0 || oldIndex >= target.symbols.length) return;

    final clampedTarget = targetIndex.clamp(0, target.symbols.length - 1);
    if (oldIndex == clampedTarget) return;

    final reordered = List<String>.from(target.symbols);
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(clampedTarget, moved);

    final updated = [
      for (final w in state.watchlists)
        if (w.id == watchlistId) w.copyWith(symbols: reordered) else w,
    ];
    final next = state.copyWith(watchlists: updated);
    emit(next);
    await _persist(next);
  }

  Future<void> _persist(WatchlistState target) {
    return _repository.save(
      WatchlistCollection(
        watchlists: target.watchlists,
        activeWatchlistId: target.activeWatchlistId,
      ),
    );
  }
}
