import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/storage/key_value_store.dart';
import '../core/storage/storage_keys.dart';
import '../domain/market/market_feed.dart';
import '../domain/portfolio/portfolio_repository.dart';
import '../domain/watchlist/watchlist_repository.dart';
import '../features/holdings/cubit/holdings_cubit.dart';
import '../features/home/home_shell.dart';
import '../features/watchlist/cubit/watchlist_cubit.dart';
import 'theme/app_theme.dart';

class TradingApp extends StatefulWidget {
  const TradingApp({
    super.key,
    required this.store,
    required this.marketFeed,
    required this.watchlistRepository,
    required this.portfolioRepository,
    this.ownsDependencies = false,
  });

  final KeyValueStore store;
  final MarketFeed marketFeed;
  final WatchlistRepository watchlistRepository;
  final PortfolioRepository portfolioRepository;
  final bool ownsDependencies;

  @override
  State<TradingApp> createState() => _TradingAppState();
}

class _TradingAppState extends State<TradingApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.store.getString(StorageKeys.themeMode) != 'light';
  }

  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
    widget.store.setString(
      StorageKeys.themeMode,
      _isDarkMode ? 'dark' : 'light',
    );
  }

  @override
  void dispose() {
    if (widget.ownsDependencies) {
      widget.portfolioRepository.dispose();
      widget.marketFeed.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => WatchlistCubit(
            repository: widget.watchlistRepository,
          ),
        ),
        BlocProvider(
          create: (_) => HoldingsCubit(
            portfolioRepository: widget.portfolioRepository,
            marketFeed: widget.marketFeed,
          ),
        ),
      ],
      child: MaterialApp(
        title: '021 Trade',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: HomeShell(
          marketFeed: widget.marketFeed,
          portfolioRepository: widget.portfolioRepository,
          isDarkMode: _isDarkMode,
          onToggleTheme: _toggleTheme,
        ),
      ),
    );
  }
}
