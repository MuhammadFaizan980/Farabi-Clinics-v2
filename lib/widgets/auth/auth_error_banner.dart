import 'package:flutter/material.dart';

import '../../utils/app_text_styles.dart';
import '../../utils/color/app_colors.dart';
import 'auth_style.dart';

/// AppErrorBanner on the clamped scale of the auth frame
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: 12.ra,
        vertical: 10.ra,
      ),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14.ra),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // not colour-only: the icon carries the same meaning
          Icon(Icons.error_outline, size: 16.ra, color: AppColors.error),
          SizedBox(width: 8.ra),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.authFieldError.copyWith(
                color: AppColors.error,
                fontSize: 13.ra,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
