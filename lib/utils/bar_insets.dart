import 'package:flutter/widgets.dart';

import 'extensions/responsive_extensions.dart';

/// the bottom inset for fixed bars (bottom nav, action bars): the device's own
/// inset, but never less than 16, so a bar does not sit flush on Android's
/// three-button system bar. iPhones already report a bigger inset and keep it.
double barBottomInset(BuildContext context) {
  final inset = MediaQuery.paddingOf(context).bottom;
  final floor = 16.rh;
  return inset > floor ? inset : floor;
}
