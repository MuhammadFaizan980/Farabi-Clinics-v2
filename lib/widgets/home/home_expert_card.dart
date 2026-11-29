import 'package:flutter/material.dart';

import '../../data/constants/app_assets.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/color/app_colors.dart';
import '../../utils/extensions/responsive_extensions.dart';

/// "Get Expert Medical Consultation": a white card at least 169 tall, radius 16,
/// 1px black 4% border and a soft upward shadow. the doctor image (168 x 190)
/// stands on the card's bottom edge and rises above its top, as in the frame.
/// the card grows with its text, so a wider device font, Arabic or a large
/// text setting can never push the copy or the link outside it.
class HomeExpertCard extends StatelessWidget {
  const HomeExpertCard({
    super.key,
    required this.title,
    required this.body,
    required this.linkLabel,
    required this.onLinkTap,
  });

  final String title;
  final String body;
  final String linkLabel;
  final VoidCallback onLinkTap;

  @override
  Widget build(BuildContext context) {
    // a fixed-art promo card: the system text size is honoured up to the point
    // where the copy would reach the doctor
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.15,
      child: _card(context),
    );
  }

  Widget _card(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsetsDirectional.symmetric(horizontal: 20.rw),
      constraints: BoxConstraints(minHeight: 169.rh),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Colors.black.withValues(alpha: 0.04),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            offset: Offset(2.rw, -4.rh),
            blurRadius: 24.r,
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            end: 23.rw,
            bottom: 0,
            child: Image.asset(
              AppAssets.imageExpertConsult,
              width: 168.rw,
              height: 190.rh,
              fit: BoxFit.contain,
              // on tall screens the slot is taller than the art: keep the
              // doctor standing on the card's edge
              alignment: Alignment.bottomCenter,
            ),
          ),
          // not positioned: this column is what gives the card its height
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(16.rw, 16.rh, 0, 14.rh),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // two lines as in the frame (the string carries the break);
                // a wider font is scaled down rather than wrapped again. the
                // doctor's head is beside it, so it may be as wide as 183
                SizedBox(
                  width: 183.rw,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      title,
                      style: AppTextStyles.expertTitle
                          .copyWith(color: Colors.black),
                    ),
                  ),
                ),
                SizedBox(height: 6.rh),
                // narrower than the title: the pointing hand is level with it
                SizedBox(
                  width: 160.rw,
                  child: Text(
                    body,
                    style: AppTextStyles.expertBody
                        .copyWith(color: Colors.black.withValues(alpha: 0.64)),
                  ),
                ),
                SizedBox(height: 10.rh),
                // in the same narrow column as the body, clear of the hand
                SizedBox(
                  width: 160.rw,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: GestureDetector(
                      onTap: onLinkTap,
                      behavior: HitTestBehavior.opaque,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            linkLabel,
                            style: AppTextStyles.expertLink.copyWith(
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.primary,
                            ),
                          ),
                          SizedBox(width: 4.rw),
                          Icon(
                            Icons.north_east,
                            size: 14.rw,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
