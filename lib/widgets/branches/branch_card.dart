import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/constants/app_assets.dart';
import '../../data/models/discovery/discovery_models.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/color/app_colors.dart';
import '../../utils/extensions/responsive_extensions.dart';

/// branch card from the branches list frame: 382 wide, radius 16, a 119 tall
/// photo inset by 8, the name (17 / 26 bold), the address with a red pin and,
/// when the branch has a phone number, the red Call button.
///
/// the frame also shows a distance and a "closes at" pill; neither is in the
/// branches payload, so they are not drawn.
class BranchCard extends StatelessWidget {
  const BranchCard({
    super.key,
    required this.branch,
    required this.language,
    required this.addressFallback,
    required this.callLabel,
    required this.onTap,
    required this.onCall,
    this.positionLabel,
    this.onPrevious,
    this.onNext,
  });

  /// "Branch 2 of 2 · Riyadh" under the photo (the branch page only)
  final String? positionLabel;

  /// round arrows over the photo's edges to move to the previous or next
  /// branch of the region (the branch page only)
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  final BranchDataModel branch;
  final String language;
  final String addressFallback;
  final String callLabel;
  final VoidCallback onTap;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final address = (branch.address ?? '').trim();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.cardBorder, width: 1),
        ),
        padding: EdgeInsetsDirectional.all(8.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Photo(branch: branch, onPrevious: onPrevious, onNext: onNext),
            if ((positionLabel ?? '').isNotEmpty)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(8.rw, 8.rh, 8.rw, 0),
                child: Text(
                  positionLabel!,
                  style: AppTextStyles.fieldError.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(8.rw, 8.rh, 8.rw, 0),
              child: Text(
                branch.names.display(language),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.listCardTitle.copyWith(
                  color: AppColors.ink,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: 8.rw),
              child: Row(
                children: [
                  SvgPicture.asset(
                    AppAssets.iconLocationPin,
                    width: 18.rw,
                    height: 18.rw,
                  ),
                  SizedBox(width: 4.rw),
                  Expanded(
                    child: Text(
                      address.isEmpty ? addressFallback : address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.branchAddress.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (branch.canCall) ...[
              SizedBox(height: 12.rh),
              Padding(
                padding: EdgeInsetsDirectional.symmetric(horizontal: 8.rw),
                child: _CallButton(label: callLabel, onTap: onCall),
              ),
            ],
            SizedBox(height: 12.rh),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.branch, this.onPrevious, this.onNext});

  final BranchDataModel branch;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final image = branch.image;
    // the branch illustration stands in until the branch has a photo
    Widget placeholder() =>
        SvgPicture.asset(AppAssets.imageBranchPlaceholder, fit: BoxFit.cover);

    return SizedBox(
      height: 119.rh,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(12.r),
          topEnd: Radius.circular(12.r),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image == null || image.isEmpty)
              placeholder()
            else
              CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                placeholder: (_, __) => placeholder(),
                errorWidget: (_, __, ___) => placeholder(),
              ),
            if (branch.ratingCount > 0)
              PositionedDirectional(
                top: 6.rh,
                end: 6.rw,
                child: _RatingPill(rating: branch.ratingAverage),
              ),
            if (onPrevious != null)
              PositionedDirectional(
                start: 6.rw,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _ArrowButton(
                    icon: Icons.chevron_left,
                    onTap: onPrevious!,
                  ),
                ),
              ),
            if (onNext != null)
              PositionedDirectional(
                end: 6.rw,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _ArrowButton(
                    icon: Icons.chevron_right,
                    onTap: onNext!,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RatingPill extends StatelessWidget {
  const _RatingPill({required this.rating});

  final num rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 49.rw,
      height: 23.rh,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.cardBorder, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.star_rounded, size: 12.rw, color: AppColors.warning),
          SizedBox(width: 4.rw),
          Text(
            rating.toStringAsFixed(1),
            style: AppTextStyles.rating.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 136.rw,
        height: 34.rh,
        padding: EdgeInsetsDirectional.fromSTEB(8.rw, 6.rh, 12.rw, 6.rh),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(100.r),
          border: Border.all(color: AppColors.callBorder, width: 1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(AppAssets.iconCall, width: 18.rw, height: 18.rw),
            SizedBox(width: 4.rw),
            Text(
              label,
              style: AppTextStyles.pillLabel.copyWith(color: AppColors.white),
            ),
          ],
        ),
      ),
    );
  }
}

/// the round white arrow over the branch photo's edge
class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 30.rw,
        height: 30.rw,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 6)],
        ),
        child: Icon(
          icon,
          size: 20.rw,
          color: AppColors.ink,
          textDirection: Directionality.of(context),
          // flips in right-to-left so "previous" stays on the leading side
        ),
      ),
    );
  }
}
