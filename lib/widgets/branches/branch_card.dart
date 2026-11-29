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
    this.isDetail = false,
    this.positionLabel,
    this.onPrevious,
    this.onNext,
  });

  /// the branch page's card ("Branch Detail Screen" frame): the photo fades
  /// into the card, and the round arrows hang over the card's side edges at the
  /// photo's lower corners. it keeps 10 clear on each side for them, so its
  /// parent gives it that much less side padding.
  final bool isDetail;

  /// "Branch 2 of 2 · Riyadh" under the photo (the branch page only)
  final String? positionLabel;

  /// move to the previous or next branch of the region (the branch page only)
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

    final card = GestureDetector(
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
            _Photo(branch: branch, fade: isDetail),
            if ((positionLabel ?? '').isNotEmpty)
              Padding(
                // clear of the arrows, which reach below the photo
                padding: EdgeInsetsDirectional.fromSTEB(8.rw, 22.rh, 8.rw, 0),
                child: Text(
                  positionLabel!,
                  style: AppTextStyles.fieldError.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                8.rw,
                (positionLabel ?? '').isNotEmpty ? 4.rh : 8.rh,
                8.rw,
                0,
              ),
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

    if (!isDetail) return card;

    // 44 arrows ending 14 below the photo (centred about 120 below the card's
    // top), 10 outside the side edges. measured from the photo's bottom so they
    // never reach the label on short or very wide screens
    Widget arrow({required bool previous, required VoidCallback onPressed}) =>
        PositionedDirectional(
          start: previous ? 0 : null,
          end: previous ? null : 0,
          top: 1 + 8.r + 119.rh - 30.rw,
          child: _ArrowButton(previous: previous, onTap: onPressed),
        );

    return Stack(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: 10.rw),
          child: card,
        ),
        if (onPrevious != null) arrow(previous: true, onPressed: onPrevious!),
        if (onNext != null) arrow(previous: false, onPressed: onNext!),
      ],
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.branch, this.fade = false});

  final BranchDataModel branch;

  /// the lower part fades into the white card (the branch page)
  final bool fade;

  @override
  Widget build(BuildContext context) {
    final image = branch.image;
    // the Figma branch illustration stands in until the branch has a photo.
    // it is shown whole, on its own background colour, so the wide slot does
    // not cut off the building
    Widget placeholder() => ColoredBox(
          color: const Color(0xFFFDF0F3),
          child: Image.asset(
            AppAssets.imageBranchPlaceholder,
            fit: BoxFit.contain,
            alignment: Alignment.bottomCenter,
          ),
        );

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
            if (fade)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.62, 1],
                    colors: [Color(0x00FFFFFF), AppColors.white],
                  ),
                ),
              ),
            if (branch.ratingCount > 0)
              PositionedDirectional(
                top: 6.rh,
                end: 6.rw,
                child: _RatingPill(rating: branch.ratingAverage),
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

/// the frame's round white arrow: 44 across with a faint grey ring. both
/// icons follow the reading direction, so "previous" points to the start side
class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.previous, required this.onTap});

  final bool previous;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = SvgPicture.asset(
      AppAssets.iconArrowNext,
      width: 18.rw,
      height: 18.rw,
      matchTextDirection: true,
    );

    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44.rw,
          height: 44.rw,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0x14707070), width: 2),
          ),
          child: previous ? Transform.flip(flipX: true, child: icon) : icon,
        ),
      ),
    );
  }
}
