import 'package:equatable/equatable.dart';

class Watchlist extends Equatable {
  Watchlist({
    required this.id,
    required this.name,
    required List<String> symbols,
  }) : symbols = List<String>.unmodifiable(symbols);

  final String id;
  final String name;
  final List<String> symbols;

  // Returns a copy of this Watchlist with updated identity, name, or symbols.
  Watchlist copyWith({String? id, String? name, List<String>? symbols}) {
    return Watchlist(
      id: id ?? this.id,
      name: name ?? this.name,
      symbols: symbols ?? this.symbols,
    );
  }

  // Serializes this Watchlist to a JSON map for local persistence.
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'symbols': symbols};

  // Parses a JSON map into an immutable Watchlist object.
  factory Watchlist.fromJson(Map<String, dynamic> json) {
    final rawSymbols = (json['symbols'] as List<dynamic>? ?? const [])
        .whereType<String>()
        .toList();
    return Watchlist(
      id: json['id'] as String,
      name: json['name'] as String,
      symbols: rawSymbols,
    );
  }

  // Returns Equatable value properties for Watchlist comparison.
  @override
  List<Object?> get props => [id, name, symbols];
}

class WatchlistCollection extends Equatable {
  WatchlistCollection({
    required List<Watchlist> watchlists,
    this.activeWatchlistId,
  }) : watchlists = List<Watchlist>.unmodifiable(watchlists);

  final List<Watchlist> watchlists;
  final String? activeWatchlistId;

  // Serializes the active watchlist ID and all watchlists to JSON.
  Map<String, dynamic> toJson() => {
    'activeWatchlistId': activeWatchlistId,
    // Converts each Watchlist model into JSON form.
    'watchlists': [for (final w in watchlists) w.toJson()],
  };

  // Parses a WatchlistCollection from stored JSON data.
  factory WatchlistCollection.fromJson(Map<String, dynamic> json) {
    final items = (json['watchlists'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(Watchlist.fromJson)
        .toList();
    return WatchlistCollection(
      watchlists: items,
      activeWatchlistId: json['activeWatchlistId'] as String?,
    );
  }

  // Returns Equatable value properties for WatchlistCollection comparison.
  @override
  List<Object?> get props => [watchlists, activeWatchlistId];
}
