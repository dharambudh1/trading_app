import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/stock_universe.dart';
import '../../../domain/watchlist/watchlist.dart';
import '../../../domain/watchlist/watchlist_repository.dart';
import 'watchlist_state.dart';

enum WatchlistNameCode { empty, tooLong, duplicate, saveFailed }

class WatchlistNameFailure extends Equatable {
  const WatchlistNameFailure(
    this.code, {
    this.name,
    this.maxLength,
  });

  final WatchlistNameCode code;
  final String? name;
  final int? maxLength;

  @override
  List<Object?> get props => [code, name, maxLength];
}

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
    if (isClosed) return;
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
    if (isClosed) return;
    emit(state.copyWith(isEditMode: !state.isEditMode));
  }

  WatchlistNameFailure? validateName(String rawName, {String? excludingId}) {
    final trimmed = rawName.trim();
    if (trimmed.isEmpty) {
      return const WatchlistNameFailure(WatchlistNameCode.empty);
    }
    if (trimmed.length > maxNameLength) {
      return const WatchlistNameFailure(
        WatchlistNameCode.tooLong,
        maxLength: maxNameLength,
      );
    }
    final normalized = trimmed.toLowerCase();
    final duplicate = state.watchlists.any(
      (w) => w.id != excludingId && w.name.trim().toLowerCase() == normalized,
    );
    if (duplicate) {
      return WatchlistNameFailure(
        WatchlistNameCode.duplicate,
        name: trimmed,
      );
    }
    return null;
  }

  /// Creates a new empty watchlist and switches to it.
  /// Returns a typed [WatchlistNameFailure] if invalid or save fails, else `null`.
  Future<WatchlistNameFailure?> createWatchlist(String rawName) async {
    if (isClosed) {
      return const WatchlistNameFailure(WatchlistNameCode.saveFailed);
    }
    final failure = validateName(rawName);
    if (failure != null) return failure;

    final previous = state;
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
    final saved = await _persist(next);
    if (!saved) {
      if (!isClosed) emit(previous);
      return const WatchlistNameFailure(WatchlistNameCode.saveFailed);
    }
    return null;
  }

  /// Renames the watchlist matching [id]. Returns failure or `null`.
  Future<WatchlistNameFailure?> renameWatchlist(
    String id,
    String rawName,
  ) async {
    if (isClosed) {
      return const WatchlistNameFailure(WatchlistNameCode.saveFailed);
    }
    final failure = validateName(rawName, excludingId: id);
    if (failure != null) return failure;

    final previous = state;
    final trimmed = rawName.trim();
    final updated = [
      for (final w in state.watchlists)
        if (w.id == id) w.copyWith(name: trimmed) else w,
    ];
    final next = state.copyWith(watchlists: updated);
    emit(next);
    final saved = await _persist(next);
    if (!saved) {
      if (!isClosed) emit(previous);
      return const WatchlistNameFailure(WatchlistNameCode.saveFailed);
    }
    return null;
  }

  Future<void> deleteWatchlist(String id) async {
    if (isClosed) return;
    final index = state.watchlists.indexWhere((w) => w.id == id);
    if (index == -1) return;

    final updated = List<Watchlist>.from(state.watchlists)..removeAt(index);
    String? nextActive = state.activeWatchlistId;
    if (nextActive == id) {
      if (updated.isEmpty) {
        nextActive = null;
      } else {
        final fallbackIndex =
            index < updated.length ? index : updated.length - 1;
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
    if (isClosed || !StockUniverse.contains(symbol)) return;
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
    if (isClosed) return;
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
    if (isClosed) return;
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

  Future<bool> _persist(WatchlistState target) async {
    try {
      await _repository.save(
        WatchlistCollection(
          watchlists: target.watchlists,
          activeWatchlistId: target.activeWatchlistId,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}
