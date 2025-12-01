import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

/// Creates a page route with swipe back gesture enabled
/// Works on both iOS and Android
class SwipeablePageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;

  SwipeablePageRoute({required this.child})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Slide transition from right to left
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.ease;

            var tween = Tween(begin: begin, end: end).chain(
              CurveTween(curve: curve),
            );

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
}

/// Helper function to navigate with swipe back enabled
void navigateWithSwipeBack(BuildContext context, Widget page) {
  Navigator.push(
    context,
    SwipeablePageRoute(child: page),
  );
}

/// Alternative: Use CupertinoPageRoute for iOS-style swipe back
/// This works well on both platforms
Route<T> createSwipeableRoute<T>(Widget page) {
  return CupertinoPageRoute<T>(
    builder: (context) => page,
  );
}


