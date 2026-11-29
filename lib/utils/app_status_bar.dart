import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// the status bar's icon colour. nearly every screen starts with the red
/// header, so white is the app-wide default; a screen with a pale top
/// annotates [onPale] over itself, and the default returns when it leaves.
class AppStatusBar {
  AppStatusBar._();

  static const SystemUiOverlayStyle onRed = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );

  static const SystemUiOverlayStyle onPale = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
  );
}
