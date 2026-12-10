import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/l10n_extensions.dart';
import '../core/storage/key_value_store.dart';
import '../domain/market/market_feed.dart';
import '../domain/portfolio/portfolio_repository.dart';
import '../domain/watchlist/watchlist_repository.dart';
import '../features/holdings/cubit/holdings_cubit.dart';
import '../features/home/home_shell.dart';
import '../features/watchlist/cubit/watchlist_cubit.dart';
import '../l10n/app_localizations.dart';
import 'preferences/preferences_cubit.dart';
import 'preferences/preferences_state.dart';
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

  // Creates the mutable state object for TradingApp.
  @override
  State<TradingApp> createState() => _TradingAppState();
}

class _TradingAppState extends State<TradingApp> {
  // Disposes owned repositories and market feed when leaving the tree.
  @override
  void dispose() {
    if (widget.ownsDependencies) {
      widget.portfolioRepository.dispose();
      widget.marketFeed.dispose();
    }
    super.dispose();
  }

  // Builds root BLoC providers and theme/locale-aware MaterialApp.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          // Creates the user preferences cubit backed by key-value storage.
          create: (_) => PreferencesCubit(store: widget.store),
        ),
        BlocProvider(
          // Creates the watchlist cubit backed by local watchlist storage.
          create: (_) => WatchlistCubit(repository: widget.watchlistRepository),
        ),
        BlocProvider(
          // Creates the holdings cubit combining portfolio store and live feed.
          create: (_) => HoldingsCubit(
            portfolioRepository: widget.portfolioRepository,
            marketFeed: widget.marketFeed,
          ),
        ),
      ],
      child: BlocBuilder<PreferencesCubit, PreferencesState>(
        // Rebuilds MaterialApp whenever theme, locale, or ticker settings change.
        builder: (context, prefs) {
          return MaterialApp(
            // Resolves the localized app title at runtime.
            onGenerateTitle: (ctx) => ctx.l10n.appTitle,
            debugShowCheckedModeBanner: false,
            scrollBehavior: const AppScrollBehavior(),
            theme: AppTheme.light(
              tickFlashStyle: prefs.tickFlashStyle,
              odometerEnabled: prefs.odometerEnabled,
            ),
            darkTheme: AppTheme.dark(
              tickFlashStyle: prefs.tickFlashStyle,
              odometerEnabled: prefs.odometerEnabled,
            ),
            themeMode: prefs.themeMode,
            locale: prefs.locale,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            // Keeps Android/iOS status and bottom navigation bars synchronized.
            builder: (ctx, child) {
              final brightness = Theme.of(ctx).brightness;
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: AppTheme.overlayStyleFor(brightness, ctx.palette),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: HomeShell(
              marketFeed: widget.marketFeed,
              portfolioRepository: widget.portfolioRepository,
            ),
          );
        },
      ),
    );
  }
}
