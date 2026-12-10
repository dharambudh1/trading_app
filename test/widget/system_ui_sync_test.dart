import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/app/preferences/preferences_cubit.dart';
import 'package:trading_app/app/theme/app_theme.dart';
import 'package:trading_app/core/storage/key_value_store.dart';
import 'package:trading_app/core/widgets/floating_nav_bar.dart';
import 'package:trading_app/core/widgets/system_ui_sync.dart';
import 'package:trading_app/data/market/mock_market_feed.dart';
import 'package:trading_app/data/portfolio/local_portfolio_repository.dart';
import 'package:trading_app/data/watchlist/local_watchlist_repository.dart';

void main() {
  const systemUiChannel = MethodChannel('com.zero21.trading_app/system_ui');

  group('SystemUiSync & navigation inset alignment', () {
    late List<Map<Object?, Object?>> recordedCalls;

    setUp(() {
      recordedCalls = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(systemUiChannel, (call) async {
            if (call.method == 'applySystemUi' && call.arguments is Map) {
              recordedCalls.add(
                Map<Object?, Object?>.from(call.arguments as Map),
              );
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(systemUiChannel, null);
    });

    testWidgets(
      'syncs native & AnnotatedRegion styles immediately across Dark, Light, and Auto OS flips',
      (tester) async {
        final binding = TestWidgetsFlutterBinding.instance;
        binding.platformDispatcher.platformBrightnessTestValue =
            Brightness.light;
        addTearDown(
          binding.platformDispatcher.clearPlatformBrightnessTestValue,
        );

        final store = MemoryKeyValueStore();
        final feed = MockMarketFeed(autoStart: false);

        await tester.pumpWidget(
          TradingApp(
            store: store,
            marketFeed: feed,
            watchlistRepository: LocalWatchlistRepository(store),
            portfolioRepository: LocalPortfolioRepository(
              store: store,
              marketFeed: feed,
            ),
            ownsDependencies: true,
          ),
        );
        await tester.pump();

        // Starts in Auto (system) mode by default, following OS Light.
        expect(recordedCalls, isNotEmpty);
        expect(recordedCalls.last['themeMode'], 'system');
        expect(recordedCalls.last['isDark'], isFalse);
        expect(
          recordedCalls.last['navColor'],
          TradingPalette.light.canvas.toARGB32(),
        );

        final cubit = tester
            .element(find.byType(FloatingNavBar))
            .read<PreferencesCubit>();

        // Switch to Dark mode -> immediate update without animation lag.
        await cubit.setThemeMode(ThemeMode.dark);
        await tester.pump();

        expect(recordedCalls.last['themeMode'], 'dark');
        expect(recordedCalls.last['isDark'], isTrue);
        expect(
          recordedCalls.last['navColor'],
          TradingPalette.dark.canvas.toARGB32(),
        );

        // Switch to Light mode -> immediate update without animation lag.
        await cubit.setThemeMode(ThemeMode.light);
        await tester.pump();

        expect(recordedCalls.last['themeMode'], 'light');
        expect(recordedCalls.last['isDark'], isFalse);
        expect(
          recordedCalls.last['navColor'],
          TradingPalette.light.canvas.toARGB32(),
        );

        var region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find
              .descendant(
                of: find.byType(SystemUiSync),
                matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
              )
              .first,
        );
        expect(region.value.statusBarIconBrightness, Brightness.dark);
        expect(region.value.systemNavigationBarIconBrightness, Brightness.dark);
        expect(region.value.statusBarBrightness, Brightness.light);

        // Switch to Auto (system) while OS is Light -> follows OS Light.
        await cubit.setThemeMode(ThemeMode.system);
        await tester.pump();

        expect(recordedCalls.last['themeMode'], 'system');
        expect(recordedCalls.last['isDark'], isFalse);

        // Flip OS brightness to Dark while on Auto -> reacts immediately.
        binding.platformDispatcher.platformBrightnessTestValue =
            Brightness.dark;
        await tester.pump();

        expect(recordedCalls.last['themeMode'], 'system');
        expect(recordedCalls.last['isDark'], isTrue);
        expect(
          recordedCalls.last['navColor'],
          TradingPalette.dark.canvas.toARGB32(),
        );

        region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find
              .descendant(
                of: find.byType(SystemUiSync),
                matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
              )
              .first,
        );
        expect(region.value.statusBarIconBrightness, Brightness.light);
        expect(
          region.value.systemNavigationBarIconBrightness,
          Brightness.light,
        );
        expect(region.value.statusBarBrightness, Brightness.dark);
      },
    );

    testWidgets(
      'FloatingNavBar paints canvas backing for 3-button, 2-button, gesture, iPhone home indicator, and omits it for physical buttons',
      (tester) async {
        final binding = TestWidgetsFlutterBinding.instance;
        binding.platformDispatcher.platformBrightnessTestValue =
            Brightness.dark;
        addTearDown(
          binding.platformDispatcher.clearPlatformBrightnessTestValue,
        );

        final store = MemoryKeyValueStore();
        final feed = MockMarketFeed(autoStart: false);

        Future<void> pumpWithBottomPadding(double bottom) async {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(
                padding: EdgeInsets.only(bottom: bottom),
                platformBrightness: Brightness.dark,
              ),
              child: TradingApp(
                store: store,
                marketFeed: feed,
                watchlistRepository: LocalWatchlistRepository(store),
                portfolioRepository: LocalPortfolioRepository(
                  store: store,
                  marketFeed: feed,
                ),
                ownsDependencies: true,
              ),
            ),
          );
          await tester.pump();
        }

        // Physical button Android / iPhone 6/7/8 (bottomInset == 0).
        await pumpWithBottomPadding(0);
        expect(
          find.descendant(
            of: find.byType(FloatingNavBar),
            matching: find.byType(ColoredBox),
          ),
          findsNothing,
        );

        // 3-button / 2-button / gesture / iPhone X+ home indicator (bottomInset > 0).
        for (final inset in [24.0, 34.0, 48.0]) {
          await pumpWithBottomPadding(inset);
          final boxFinder = find.descendant(
            of: find.byType(FloatingNavBar),
            matching: find.byType(ColoredBox),
          );
          expect(boxFinder, findsOneWidget);
          final coloredBox = tester.widget<ColoredBox>(boxFinder);
          expect(coloredBox.color, TradingPalette.dark.canvas);
        }

        // Switching to Light updates the nav bar backing color immediately.
        final cubit = tester
            .element(find.byType(FloatingNavBar))
            .read<PreferencesCubit>();
        await cubit.setThemeMode(ThemeMode.light);
        await tester.pump();

        final coloredBox = tester.widget<ColoredBox>(
          find.descendant(
            of: find.byType(FloatingNavBar),
            matching: find.byType(ColoredBox),
          ),
        );
        expect(coloredBox.color, TradingPalette.light.canvas);
      },
    );
  });
}
