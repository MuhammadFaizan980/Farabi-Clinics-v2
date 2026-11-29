import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

/// the scale of the auth frame, clamped as in the HR app: the width against the
/// 414 design, held to 0.8 - 1.25 so an iPad or a phone on its side is not
/// blown up. only the auth frame uses it, the rest of the app keeps `.r`.
extension AuthResponsiveNum on num {
  /// an auth-frame size, gap, radius or font size
  double get ra => this * (100.w / 414).clamp(0.8, 1.25);
}

/// marks the part of the tree that sits in the auth frame. the shared fields
/// and the shared button read it to take the sign-in styling there, so every
/// other screen keeps its own.
class AuthFrameScope extends InheritedWidget {
  const AuthFrameScope({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthFrameScope>() != null;

  @override
  bool updateShouldNotify(AuthFrameScope oldWidget) => false;
}

/// the neutral colours of the auth frame, the ones of the HR app's sign-in
/// page. the brand red stays in AppColors.
class AuthColors {
  AuthColors._();

  /// the canvas under the header
  static const Color page = Color(0xFFF5F5F5);
  static const Color fieldFill = Color(0xFFF5F5F5);

  /// labels, the card subtitle and the other grey copy
  static const Color subText = Color(0xFF525252);
  static const Color hint = Color(0xFF6C6C6C);

  /// the edge of the field that is being typed in
  static const Color focusEdge = Color(0xFF050505);
  static const Color error = Color(0xFFC21D21);

  /// the faint edge of the card and of the plate round it
  static const Color edgeInk = Color(0xFF211722);
}

ShapeBorder authShape(double radius, {BorderSide side = BorderSide.none}) =>
    RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
      side: side,
    );
