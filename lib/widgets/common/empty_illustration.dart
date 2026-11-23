import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../utils/app_text_styles.dart';
import '../../utils/color/app_colors.dart';
import '../../utils/extensions/responsive_extensions.dart';

/// the Figma empty state: an illustration over a bold title and, optionally, a
/// grey line of body text. used for "No Appointment Found!" and "No Doctor
/// Available!".
class EmptyIllustration extends StatelessWidget {
  const EmptyIllustration({
    super.key,
    required this.asset,
    required this.title,
    this.subtitle,
    this.size = 96,
    this.circle = false,
  });

  final String asset;
  final String title;
  final String? subtitle;
  final double size;

  /// draws a soft grey disc behind the artwork (the "No Doctor" icon has none)
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final art = SvgPicture.asset(
      asset,
      width: circle ? (size * 0.56).rw : size.rw,
      height: circle ? (size * 0.56).rw : size.rw,
    );

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: 32.rw),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          circle
              ? Container(
                  width: size.rw,
                  height: size.rw,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0x1FD2D6DD),
                    shape: BoxShape.circle,
                  ),
                  child: art,
                )
              : art,
          SizedBox(height: 12.rh),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.listCardTitle.copyWith(
              color: AppColors.ink,
              fontSize: 16.rf,
              height: 22 / 16,
            ),
          ),
          if ((subtitle ?? '').isNotEmpty) ...[
            SizedBox(height: 4.rh),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.profileBody.copyWith(
                color: AppColors.inkSecondary,
                fontSize: 13.rf,
                height: 18 / 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
