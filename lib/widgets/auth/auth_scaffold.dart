import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/constants/app_assets.dart';
import '../../utils/app_status_bar.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/color/app_colors.dart';
import 'auth_style.dart';

/// shared frame for every signed-out screen. there are no auth frames in the
/// figma file, so it takes the layout of the HR app's sign-in page in the
/// booking brand: a red header (bottom radius 24) with the white FARABI
/// wordmark and, when given, a large [headerTitle]; below them a white card on
/// a soft plate that lies across the header's bottom edge and holds the title,
/// fields and actions on the `#F5F5F5` canvas. the whole page scrolls.
///
/// heights, gaps and text scale with the width, within limits (`.ra`).
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    this.title,
    required this.child,
    this.subtitle,
    this.showBack = true,
    this.headerTitle,
  });

  /// the heading inside the card
  final String? title;
  final String? subtitle;
  final Widget child;
  final bool showBack;

  /// the large two-line title in the header, over the card
  final String? headerTitle;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final top = insets.top;
    final canPop = showBack && Navigator.of(context).canPop();
    // the design has a 44 status bar, a taller one pushes the page down
    final headerHeight = 502.ra + math.max(0.0, top - 44.ra);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppStatusBar.onRed,
      child: Scaffold(
        backgroundColor: AuthColors.page,
        resizeToAvoidBottomInset: true,
        body: AuthFrameScope(
          child: Stack(
            fit: StackFit.expand,
            children: [
              SingleChildScrollView(
                // no bounce, so the canvas never shows above the red header
                physics: const ClampingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      height: headerHeight,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: AppColors.primary,
                          shape: RoundedSuperellipseBorder(
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(24.ra),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        SizedBox(height: top + 23.ra),
                        // the design has the top slot and the title 2 to the
                        // start of the middle of the page
                        Padding(
                          padding: EdgeInsetsDirectional.only(end: 4.ra),
                          child: SizedBox(
                            height: 36.ra,
                            child: Center(
                              child: SvgPicture.asset(
                                AppAssets.logoWordmarkWhite,
                                width: 128.ra,
                                height: 26.ra,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 40.ra),
                        if (headerTitle != null) ...[
                          _HeaderTitle(title: headerTitle!),
                          SizedBox(height: 20.ra),
                        ],
                        _AuthCard(
                          title: title,
                          subtitle: subtitle,
                          child: child,
                        ),
                        SizedBox(height: insets.bottom + 24.ra),
                      ],
                    ),
                    if (canPop)
                      PositionedDirectional(
                        start: 8.ra,
                        // the 48 button is centred on the wordmark's slot
                        top: top + 41.ra - 24,
                        child: IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: Icon(
                            Icons.arrow_back_ios_new,
                            size: 20.ra,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // unseen at rest; once the page has scrolled it keeps the white
              // status bar icons off the white card
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: top,
                child: const ColoredBox(color: AppColors.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// two lines in an 80 tall slot of the header. with large system text it takes
/// more lines and the slot grows, so no word is ever cut off.
class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final style = AppTextStyles.authHeaderTitle.copyWith(
      color: AppColors.white,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: 80.ra),
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: 22.ra, end: 26.ra),
        // already 40pt: it follows the system text size up to twice that. any
        // taller and the white words would run off the red header
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 2,
          child: Text(
            title,
            textAlign: TextAlign.center,
            // tracking would break the joins between Arabic letters
            style: isRtl ? style.copyWith(letterSpacing: 0) : style,
          ),
        ),
      ),
    );
  }
}

/// the white card and the translucent plate round it
class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String? title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final edge = BorderSide(color: AuthColors.edgeInk.withAlpha(15));

    return Container(
      margin: EdgeInsetsDirectional.only(start: 5.ra, end: 6.ra),
      padding: EdgeInsetsDirectional.all(8.ra),
      decoration: ShapeDecoration(
        color: AppColors.white.withAlpha(31),
        shape: authShape(24.ra),
      ),
      // the edges are painted over the boxes, so they take no room
      foregroundDecoration: ShapeDecoration(
        shape: authShape(24.ra, side: edge),
      ),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: 484.ra),
        padding: EdgeInsetsDirectional.fromSTEB(22.ra, 32.ra, 20.ra, 40.ra),
        decoration: ShapeDecoration(
          color: AppColors.white,
          shape: authShape(24.ra),
        ),
        foregroundDecoration: ShapeDecoration(
          shape: authShape(24.ra, side: edge),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              Text(
                title!,
                style: AppTextStyles.authCardHeading.copyWith(
                  color: AppColors.black,
                ),
              ),
            if (subtitle != null) ...[
              SizedBox(height: 4.ra),
              Text(
                subtitle!,
                style: AppTextStyles.authCardSubtitle.copyWith(
                  color: AuthColors.subText,
                ),
              ),
            ],
            if (title != null) SizedBox(height: 24.ra),
            child,
          ],
        ),
      ),
    );
  }
}

/// a red inline link, used for "forgot password", "sign up" and similar.
class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    required this.label,
    required this.onTap,
    this.underline = true,
    this.color,
    this.style,
    this.verticalPadding,
  });

  final String label;
  final VoidCallback? onTap;
  final bool underline;
  final Color? color;

  /// the text style when it is not the usual link one
  final TextStyle? style;

  /// the design space over and under the text, 6 when not given
  final double? verticalPadding;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: (verticalPadding ?? 6).ra,
        ),
        child: Text(
          label,
          style: (style ?? AppTextStyles.authLink).copyWith(
            color: tint,
            decoration: underline ? TextDecoration.underline : null,
            decorationColor: tint,
          ),
        ),
      ),
    );
  }
}
