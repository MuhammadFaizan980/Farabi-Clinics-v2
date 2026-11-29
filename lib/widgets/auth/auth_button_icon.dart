import 'package:flutter/material.dart';

import 'auth_style.dart';

/// the icon of a button of the auth card: a 21 box with the drawing in the
/// middle of it. [width] and [height] are the drawing's own design size.
class AuthButtonIcon extends StatelessWidget {
  const AuthButtonIcon({
    super.key,
    required this.asset,
    required this.width,
    required this.height,
  });

  final String asset;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 21.ra,
      height: 21.ra,
      child: Center(
        child: Image.asset(asset, width: width.ra, height: height.ra),
      ),
    );
  }
}
