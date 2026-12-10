import 'package:material_ui/material_ui.dart';

/// Lifecycle-safe navigation and modal helpers preventing double-opens,
/// double-pops onto underlying routes, and unmounted-context crashes.
abstract final class SafeNav {
  /// Returns `true` when [context] is mounted and its own route is currently
  /// active on top of the navigator stack.
  static bool canPresent(BuildContext context) {
    if (!context.mounted) return false;
    final route = ModalRoute.of(context);
    return route == null || route.isCurrent;
  }

  /// Pushes [route] only if [context] is mounted and currently active.
  static Future<T?> push<T>(BuildContext context, Route<T> route) {
    if (!canPresent(context)) return Future<T?>.value();
    return Navigator.of(context).push<T>(route);
  }

  /// Replaces the current route only if [context] is mounted and active.
  static Future<T?> pushReplacement<T, TO>(
    BuildContext context,
    Route<T> route, {
    TO? result,
  }) {
    if (!canPresent(context)) return Future<T?>.value();
    return Navigator.of(context).pushReplacement<T, TO>(route, result: result);
  }

  /// Pops the current route safely without accidentally popping underlying
  /// routes if triggered multiple times during dismissal animations.
  static Future<bool> pop<T>(BuildContext context, [T? result]) {
    if (!context.mounted) return Future<bool>.value(false);
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) {
      return Future<bool>.value(false);
    }
    return Navigator.of(context).maybePop<T>(result);
  }

  /// Shows a modal dialog guarded against double-triggering.
  static Future<T?> showAppDialog<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) {
    if (!canPresent(context)) return Future<T?>.value();
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: builder,
    );
  }

  /// Shows a modal bottom sheet guarded against double-triggering, using a
  /// transparent container so the inner [AppBottomSheetSurface] tracks live
  /// theme switches seamlessly without color glitches.
  static Future<T?> showSheet<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool isScrollControlled = true,
  }) {
    if (!canPresent(context)) return Future<T?>.value();
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: builder,
    );
  }
}
