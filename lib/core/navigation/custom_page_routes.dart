import 'package:flutter/material.dart';

/// Custom page route with smooth fade transition
class FadePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Duration duration;

  FadePageRoute({
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    super.settings,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => child,
         transitionDuration: duration,
         reverseTransitionDuration: duration,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return FadeTransition(opacity: animation, child: child);
         },
       );
}

/// Custom page route with slide transition
class SlidePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Duration duration;
  final SlideDirection direction;

  SlidePageRoute({
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.direction = SlideDirection.rightToLeft,
    super.settings,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => child,
         transitionDuration: duration,
         reverseTransitionDuration: duration,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           Offset begin;
           const end = Offset.zero;

           switch (direction) {
             case SlideDirection.rightToLeft:
               begin = const Offset(1.0, 0.0);
               break;
             case SlideDirection.leftToRight:
               begin = const Offset(-1.0, 0.0);
               break;
             case SlideDirection.topToBottom:
               begin = const Offset(0.0, -1.0);
               break;
             case SlideDirection.bottomToTop:
               begin = const Offset(0.0, 1.0);
               break;
           }

           const curve = Curves.easeInOutCubic;
           final tween = Tween(
             begin: begin,
             end: end,
           ).chain(CurveTween(curve: curve));

           return SlideTransition(
             position: animation.drive(tween),
             child: child,
           );
         },
       );
}

/// Custom page route with scale transition
class ScalePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Duration duration;

  ScalePageRoute({
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    super.settings,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => child,
         transitionDuration: duration,
         reverseTransitionDuration: duration,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           const curve = Curves.easeInOutCubic;
           final tween = Tween(
             begin: 0.0,
             end: 1.0,
           ).chain(CurveTween(curve: curve));

           return ScaleTransition(
             scale: animation.drive(tween),
             child: FadeTransition(opacity: animation, child: child),
           );
         },
       );
}

/// Cupertino-style page route
class CupertinoSlidePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final Duration duration;

  CupertinoSlidePageRoute({
    required this.child,
    this.duration = const Duration(milliseconds: 350),
    super.settings,
  }) : super(
         pageBuilder: (context, animation, secondaryAnimation) => child,
         transitionDuration: duration,
         reverseTransitionDuration: duration,
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           const begin = Offset(1.0, 0.0);
           const end = Offset.zero;
           const curve = Curves.easeOut;

           final tween = Tween(
             begin: begin,
             end: end,
           ).chain(CurveTween(curve: curve));

           final offsetAnimation = animation.drive(tween);

           return SlideTransition(position: offsetAnimation, child: child);
         },
       );
}

/// Slide direction enum
enum SlideDirection { rightToLeft, leftToRight, topToBottom, bottomToTop }

/// Navigation helper class with smooth transitions
class SmoothNavigator {
  /// Navigate with fade transition
  static Future<T?> fadeToPage<T>(
    BuildContext context,
    Widget page, {
    Duration duration = const Duration(milliseconds: 300),
    bool replace = false,
  }) {
    final route = FadePageRoute<T>(child: page, duration: duration);

    if (replace) {
      return Navigator.of(context).pushReplacement(route);
    } else {
      return Navigator.of(context).push(route);
    }
  }

  /// Navigate with slide transition
  static Future<T?> slideToPage<T>(
    BuildContext context,
    Widget page, {
    Duration duration = const Duration(milliseconds: 300),
    SlideDirection direction = SlideDirection.rightToLeft,
    bool replace = false,
  }) {
    final route = SlidePageRoute<T>(
      child: page,
      duration: duration,
      direction: direction,
    );

    if (replace) {
      return Navigator.of(context).pushReplacement(route);
    } else {
      return Navigator.of(context).push(route);
    }
  }

  /// Navigate with scale transition
  static Future<T?> scaleToPage<T>(
    BuildContext context,
    Widget page, {
    Duration duration = const Duration(milliseconds: 300),
    bool replace = false,
  }) {
    final route = ScalePageRoute<T>(child: page, duration: duration);

    if (replace) {
      return Navigator.of(context).pushReplacement(route);
    } else {
      return Navigator.of(context).push(route);
    }
  }

  /// Navigate with Cupertino-style slide transition
  static Future<T?> cupertinoSlideToPage<T>(
    BuildContext context,
    Widget page, {
    Duration duration = const Duration(milliseconds: 350),
    bool replace = false,
  }) {
    final route = CupertinoSlidePageRoute<T>(child: page, duration: duration);

    if (replace) {
      return Navigator.of(context).pushReplacement(route);
    } else {
      return Navigator.of(context).push(route);
    }
  }
}

/// Custom page transition builder for global app transitions
class CustomPageTransitionBuilder extends PageTransitionsBuilder {
  const CustomPageTransitionBuilder();

  @override
  Widget buildTransitions<T extends Object?>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // Use slide transition for most screens
    const begin = Offset(1.0, 0.0);
    const end = Offset.zero;
    const curve = Curves.easeInOutCubic;

    final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

    return SlideTransition(position: animation.drive(tween), child: child);
  }
}
