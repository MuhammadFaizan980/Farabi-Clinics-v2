import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/constants/app_assets.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/color/app_colors.dart';
import '../../utils/extensions/responsive_extensions.dart';
import '../auth/auth_field.dart';
import '../auth/auth_style.dart';

/// the field box used across the app: 52 tall, radius 14, `#FBFBFB` fill and a
/// black 8% hairline (the doctors search pill's tokens). focus draws the brand
/// red border, an error draws the error red.
class AppFieldDecoration {
  AppFieldDecoration._();

  static BoxDecoration box({bool focused = false, bool hasError = false}) {
    final Color color = hasError
        ? AppColors.error
        : focused
        ? AppColors.primary
        : AppColors.hairline8;
    return BoxDecoration(
      color: AppColors.fieldFill,
      borderRadius: BorderRadius.circular(14.r),
      border: Border.all(color: color, width: focused || hasError ? 1.5 : 1),
    );
  }
}

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.errorText,
    this.obscure = false,
    this.keyboardType,
    this.maxLength,
    this.digitsOnly = false,
    this.onChanged,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.letterSpacing,
    this.formatters,
    this.authLabelGap = 6,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;

  /// extra input formatters (a date mask, for instance)
  final List<TextInputFormatter>? formatters;

  /// already-localised message. the view model decides when this is non-null.
  final String? errorText;

  /// a password field. it gets its own show / hide eye, starting hidden.
  final bool obscure;
  final TextInputType? keyboardType;
  final int? maxLength;
  final bool digitsOnly;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;
  final TextAlign textAlign;
  final double? letterSpacing;

  /// the design space between the label and the box in the auth frame, where
  /// the first field of a card has 8 and the others 6. unused elsewhere.
  final double authLabelGap;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _focus = FocusNode();
  late bool _hidden = widget.obscure;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    // a field never moves in or out of the auth frame, so its tree is stable
    if (AuthFrameScope.of(context)) return _buildAuth(hasError);

    final textStyle = AppTextStyles.fieldText.copyWith(
      color: AppColors.ink,
      letterSpacing: widget.letterSpacing,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.fieldLabel.copyWith(color: AppColors.ink),
        ),
        SizedBox(height: 8.rh),
        Container(
          height: 52.rh,
          padding: EdgeInsetsDirectional.symmetric(horizontal: 16.rw),
          decoration: AppFieldDecoration.box(
            focused: _focus.hasFocus,
            hasError: hasError,
          ),
          child: Row(
            children: [
              Expanded(
                child: _input(
                  style: textStyle,
                  cursorColor: AppColors.primary,
                  decoration: InputDecoration(
                    isDense: true,
                    counterText: '',
                    border: InputBorder.none,
                    hintText: widget.hint,
                    hintStyle: AppTextStyles.fieldText.copyWith(
                      color: AppColors.inkSecondary.withValues(alpha: 0.64),
                    ),
                  ),
                ),
              ),
              if (widget.obscure)
                GestureDetector(
                  onTap: () => setState(() => _hidden = !_hidden),
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(start: 8.rw),
                    child: Icon(
                      _hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20.rw,
                      color: AppColors.iconGrey,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (hasError)
          Padding(
            padding: EdgeInsetsDirectional.only(top: 6.rh, start: 2.rw),
            child: Row(
              children: [
                Icon(Icons.error_outline, size: 14.rw, color: AppColors.error),
                SizedBox(width: 4.rw),
                Expanded(
                  child: Text(
                    widget.errorText!,
                    style: AppTextStyles.fieldError.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _input({
    required TextStyle style,
    required Color cursorColor,
    required InputDecoration decoration,
  }) {
    return TextField(
      controller: widget.controller,
      focusNode: _focus,
      obscureText: _hidden,
      keyboardType: widget.keyboardType,
      maxLength: widget.maxLength,
      textInputAction: widget.textInputAction,
      textAlign: widget.textAlign,
      onChanged: widget.onChanged,
      inputFormatters: [
        if (widget.digitsOnly) FilteringTextInputFormatter.digitsOnly,
        ...?widget.formatters,
      ],
      cursorColor: cursorColor,
      style: style,
      decoration: decoration,
    );
  }

  Widget _buildAuth(bool hasError) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthFieldLabel(label: widget.label, hasError: hasError),
        SizedBox(height: widget.authLabelGap.ra),
        // the text itself is only one line tall, the whole box takes the tap
        GestureDetector(
          onTap: _focus.requestFocus,
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          child: AuthFieldBox(
            focused: _focus.hasFocus,
            hasError: hasError,
            padding: EdgeInsetsDirectional.only(
              start: 16.ra,
              end: widget.obscure ? 0 : 20.ra,
            ),
            child: Row(
              children: [
                Expanded(
                  child: _input(
                    style: AppTextStyles.authFieldText.copyWith(
                      color: AppColors.black,
                      letterSpacing: widget.letterSpacing,
                    ),
                    cursorColor: AppColors.black,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      counterText: '',
                      border: InputBorder.none,
                      hintText: widget.hint,
                      hintMaxLines: 1,
                      hintStyle: AppTextStyles.authFieldHint.copyWith(
                        color: AuthColors.hint,
                      ),
                    ),
                  ),
                ),
                if (widget.obscure) _authEye(),
              ],
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: EdgeInsetsDirectional.only(top: 6.ra, start: 4.ra),
            child: Text(
              widget.errorText!,
              style: AppTextStyles.authFieldError.copyWith(
                color: AuthColors.error,
              ),
            ),
          ),
      ],
    );
  }

  /// the eye is 20 from the end of the box, its touch area reaches further
  /// than the icon. a hidden password shows the crossed-out eye.
  Widget _authEye() {
    return GestureDetector(
      onTap: () => setState(() => _hidden = !_hidden),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 48.ra,
        height: 48.ra,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: 20.ra, top: 2.ra),
            child: SizedBox(
              width: 20.ra,
              height: 20.ra,
              child: Center(
                child: Image.asset(
                  _hidden ? AppAssets.authEyeOff : AppAssets.authEye,
                  width: 20.ra,
                  height: _hidden ? 20.ra : 15.33.ra,
                  color: AppColors.black.withAlpha(143),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
