import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Synchronizes Android & iOS system status bar, navigation bar (3-button,
/// 2-button, gesture, or home indicator), and keyboard/trait styles immediately
/// whenever [themeMode] switches (`Auto`, `Light`, `Dark`) or OS brightness flips.
class SystemUiSync extends StatefulWidget {
  const SystemUiSync({
    super.key,
    required this.themeMode,
    required this.palette,
    required this.child,
  });

  final ThemeMode themeMode;
  final TradingPalette palette;
  final Widget child;

  /// Resolves effective Dark/Light brightness considering [ThemeMode.system].
  static Brightness resolveEffectiveBrightness(
    ThemeMode mode,
    Brightness platformBrightness,
  ) {
    return switch (mode) {
      ThemeMode.dark => Brightness.dark,
      ThemeMode.light => Brightness.light,
      ThemeMode.system => platformBrightness,
    };
  }

  @override
  // Creates observer state keeping Flutter and native platform bars in sync.
  State<SystemUiSync> createState() => _SystemUiSyncState();
}

class _SystemUiSyncState extends State<SystemUiSync> with WidgetsBindingObserver {
  static const MethodChannel _channel = MethodChannel(
    'com.zero21.trading_app/system_ui',
  );

  Brightness? _lastSyncedBrightness;
  ThemeMode? _lastSyncedMode;
  Color? _lastSyncedCanvas;

  @override
  // Registers OS brightness observer and applies initial native system UI chrome.
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _applySync();
    _scheduleSync(force: true);
  }

  @override
  // Re-syncs native system bars immediately when app themeMode or palette changes.
  void didUpdateWidget(covariant SystemUiSync oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.themeMode != widget.themeMode ||
        oldWidget.palette.canvas != widget.palette.canvas) {
      _applySync();
      _scheduleSync(force: true);
    }
  }

  @override
  // Re-syncs immediately when phone OS Dark/Light mode flips while on Auto theme.
  void didChangePlatformBrightness() {
    super.didChangePlatformBrightness();
    if (mounted) {
      _applySync(force: true);
      _scheduleSync(force: true);
    }
  }

  @override
  // Re-syncs system bars on app resume in case OS theme or nav mode changed.
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && mounted) {
      _applySync(force: true);
      _scheduleSync(force: true);
    }
  }

  @override
  // Re-syncs system bars when insets/navigation mode (gesture/2-btn/3-btn) change.
  void didChangeMetrics() {
    super.didChangeMetrics();
    if (mounted) {
      _applySync(force: true);
      _scheduleSync(force: true);
    }
  }

  @override
  // Unregisters platform brightness observer cleanly on dispose.
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Computes current resolved brightness from app ThemeMode and OS setting.
  Brightness _currentBrightness() {
    final platform = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    return SystemUiSync.resolveEffectiveBrightness(widget.themeMode, platform);
  }

  // Schedules system UI chrome update cleanly after current frame settles.
  void _scheduleSync({bool force = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _applySync(force: force);
    });
  }

  // Pushes synchronized overlay styling to both Flutter SystemChrome and native code.
  void _applySync({bool force = false}) {
    final brightness = _currentBrightness();
    final palette = brightness == Brightness.dark
        ? TradingPalette.dark
        : TradingPalette.light;

    if (!force &&
        _lastSyncedBrightness == brightness &&
        _lastSyncedMode == widget.themeMode &&
        _lastSyncedCanvas == palette.canvas) {
      return;
    }

    _lastSyncedBrightness = brightness;
    _lastSyncedMode = widget.themeMode;
    _lastSyncedCanvas = palette.canvas;

    final style = AppTheme.overlayStyleFor(brightness, palette);
    SystemChrome.setSystemUIOverlayStyle(style);

    unawaited(
      _channel
          .invokeMethod<void>('applySystemUi', {
            'themeMode': widget.themeMode.name,
            'isDark': brightness == Brightness.dark,
            'navColor': palette.canvas.toARGB32(),
          })
          // Safely ignore missing native implementation during headless unit/widget tests.
          .catchError((_) {}),
    );
  }

  @override
  // Wraps app subtree with reactive AnnotatedRegion styling matching theme.
  Widget build(BuildContext context) {
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final effectiveBrightness = SystemUiSync.resolveEffectiveBrightness(
      widget.themeMode,
      platformBrightness,
    );
    final resolvedPalette = effectiveBrightness == Brightness.dark
        ? TradingPalette.dark
        : TradingPalette.light;
    final overlayStyle = AppTheme.overlayStyleFor(
      effectiveBrightness,
      resolvedPalette,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      sized: false,
      child: widget.child,
    );
  }
}
