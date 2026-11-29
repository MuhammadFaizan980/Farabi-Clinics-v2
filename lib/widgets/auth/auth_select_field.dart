import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/constants/app_assets.dart';
import '../../data/constants/locale_keys.g.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/color/app_colors.dart';
import '../sheet/app_sheet.dart';
import 'auth_field.dart';
import 'auth_style.dart';

/// the select of the auth frame: it looks like the text fields next to it and
/// opens the same bottom sheet as AppDropdownField.
class AuthSelectField<T> extends StatelessWidget {
  const AuthSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.onChanged,
    this.value,
    this.hint,
    this.labelGap = 6,
  });

  final String label;
  final String? hint;
  final T? value;
  final List<SheetOption<T>> options;
  final ValueChanged<T?> onChanged;

  /// the design space between the label and the box
  final double labelGap;

  @override
  Widget build(BuildContext context) {
    String? selectedLabel;
    for (final option in options) {
      if (option.value == value) selectedLabel = option.label;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthFieldLabel(label: label),
        SizedBox(height: labelGap.ra),
        GestureDetector(
          onTap: () => _open(context),
          behavior: HitTestBehavior.opaque,
          child: AuthFieldBox(
            padding: EdgeInsetsDirectional.only(start: 16.ra, end: 16.ra),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    selectedLabel ?? hint ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: selectedLabel != null
                        ? AppTextStyles.authFieldText.copyWith(
                            color: AppColors.black,
                          )
                        : AppTextStyles.authFieldHint.copyWith(
                            color: AuthColors.hint,
                          ),
                  ),
                ),
                SizedBox(width: 8.ra),
                SvgPicture.asset(
                  AppAssets.iconChevronDown,
                  width: 11.ra,
                  height: 7.ra,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _open(BuildContext context) async {
    if (options.isEmpty) return;
    FocusScope.of(context).unfocus();

    final pick = await showSelectSheet<T?>(
      context,
      title: label.replaceAll('*', '').trim(),
      selected: value,
      searchable: options.length > 8,
      searchHint: LocaleKeys.common_search.tr(),
      options: [
        for (final option in options)
          SheetOption<T?>(value: option.value, label: option.label),
      ],
    );
    if (pick != null) onChanged(pick.value);
  }
}
