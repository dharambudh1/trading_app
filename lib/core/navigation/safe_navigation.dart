import 'package:material_ui/material_ui.dart';

/// Custom smooth page route pairing subtle horizontal/vertical slide with fade.
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({required WidgetBuilder builder, bool verticalReveal = false})
    : super(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 230),
        // Constructs the routed destination widget cleanly.
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        // Animates incoming glide+fade and subtle outgoing depth parallax.
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final primaryCurve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          final exitCurve = CurvedAnimation(
            parent: secondaryAnimation,
            curve: Curves.easeOutCubic,
          );

          final beginOffset = verticalReveal
              ? const Offset(0, 0.06)
              : const Offset(0.08, 0);

          return SlideTransition(
            position: Tween<Offset>(
              begin: beginOffset,
              end: Offset.zero,
            ).animate(primaryCurve),
            child: FadeTransition(
              opacity: primaryCurve,
              child: ScaleTransition(
                scale: Tween<double>(begin: 1.0, end: 0.97).animate(exitCurve),
                child: child,
              ),
            ),
          );
        },
      );
}

/// Lifecycle-safe navigation and modal helpers preventing double-opens,
/// double-pops onto underlying routes, and unmounted-context crashes.
abstract final class SafeNav {
  /// Returns true when context is mounted and currently on top of the stack.
  static bool canPresent(BuildContext context) {
    if (!context.mounted) return false;
    final route = ModalRoute.of(context);
    return route == null || route.isCurrent;
  }

  /// Pushes a custom animated route only if the caller route is active.
  static Future<T?> push<T>(BuildContext context, WidgetBuilder builder) {
    if (!canPresent(context)) return Future<T?>.value();
    return Navigator.of(context).push<T>(AppPageRoute<T>(builder: builder));
  }

  /// Replaces the current route with a smooth animated transition.
  static Future<T?> pushReplacement<T, TO>(
    BuildContext context,
    WidgetBuilder builder, {
    TO? result,
    bool verticalReveal = false,
  }) {
    if (!canPresent(context)) return Future<T?>.value();
    return Navigator.of(context).pushReplacement<T, TO>(
      AppPageRoute<T>(builder: builder, verticalReveal: verticalReveal),
      result: result,
    );
  }

  /// Pops the current route safely without popping underlying routes on double-tap.
  static Future<bool> pop<T>(BuildContext context, [T? result]) {
    if (!context.mounted) return Future<bool>.value(false);
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) {
      return Future<bool>.value(false);
    }
    return Navigator.of(context).maybePop<T>(result);
  }

  /// Displays a scale-and-fade dialog guarded against duplicate opening.
  static Future<T?> showAppDialog<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) {
    if (!canPresent(context)) return Future<T?>.value();
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 220),
      // Builds the dialog content inside the modal route context.
      pageBuilder: (ctx, animation, secondaryAnimation) => builder(ctx),
      // Animates gentle scale-in and opacity fade for dialogs.
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  /// Displays a theme-reactive modal bottom sheet guarded against double-opens.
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
