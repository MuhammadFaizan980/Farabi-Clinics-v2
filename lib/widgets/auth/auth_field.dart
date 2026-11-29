import 'package:flutter/material.dart';

import '../../utils/app_text_styles.dart';
import '../../utils/color/app_colors.dart';
import 'auth_style.dart';

/// the label over a field of the auth frame: capitals in a 15 row, set in a
/// little from the edge of the box. capitals change nothing in Arabic.
class AuthFieldLabel extends StatelessWidget {
  const AuthFieldLabel({super.key, required this.label, this.hasError = false});

  final String label;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 4.ra),
      // a minimum, not a fixed height, so large system text is not clipped
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: 15.ra),
        child: Text(
          label.toUpperCase(),
          style: AppTextStyles.authFieldLabel.copyWith(
            color: hasError ? AuthColors.error : AuthColors.subText,
          ),
        ),
      ),
    );
  }
}

/// the 48 tall box of a field of the auth frame. while it is typed in it turns
/// white, a little less round, with a black edge and a soft band inside it.
///
/// every state keeps the same widgets in the same places: a layer that came or
/// went with the focus would rebuild the text field and drop the keyboard.
class AuthFieldBox extends StatelessWidget {
  const AuthFieldBox({
    super.key,
    required this.child,
    this.focused = false,
    this.hasError = false,
    this.padding = EdgeInsetsDirectional.zero,
  });

  final Widget child;
  final bool focused;
  final bool hasError;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = (focused ? 10 : 12).ra;
    final edge = 1.25.ra;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // the black edge of a focused field is outside of its box
        Positioned.fill(
          left: -edge,
          top: -edge,
          right: -edge,
          bottom: -edge,
          child: focused
              ? DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: authShape(
                      radius + edge,
                      side: BorderSide(
                        color: AuthColors.focusEdge,
                        width: edge,
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Container(
          height: 48.ra,
          padding: padding,
          decoration: ShapeDecoration(
            color: focused ? AppColors.white : AuthColors.fieldFill,
            shape: authShape(
              radius,
              side: hasError
                  ? const BorderSide(color: AuthColors.error)
                  : (focused
                        ? BorderSide.none
                        : BorderSide(color: AppColors.black.withAlpha(15))),
            ),
          ),
          // always set, empty while not focused (see above)
          foregroundDecoration: ShapeDecoration(
            shape: authShape(
              radius,
              side: focused
                  ? BorderSide(
                      color: AuthColors.focusEdge.withAlpha(31),
                      width: 4,
                    )
                  : BorderSide.none,
            ),
          ),
          child: child,
        ),
      ],
    );
  }
}
