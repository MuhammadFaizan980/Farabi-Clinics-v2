import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/constants/locale_keys.g.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/color/app_colors.dart';
import '../sheet/app_sheet.dart';
import '../../utils/extensions/responsive_extensions.dart';
import '../../utils/phone_country.dart';
import '../../utils/phone_field_controller.dart';
import '../auth/auth_field.dart';
import '../auth/auth_style.dart';
import 'app_text_field.dart';

/// the site's phone input: a country box (flag and dial code, opening a
/// searchable list that is filled from the countries api) next to the number.
/// it stays left-to-right in Arabic too, as the site's does.
class CountryPhoneField extends StatefulWidget {
  const CountryPhoneField({
    super.key,
    required this.controller,
    this.onChanged,
    this.authLabelGap = 6,
  });

  final PhoneFieldController controller;
  final VoidCallback? onChanged;

  /// the design space between the label and the box in the auth frame, where
  /// the first field of a card has 8 and the others 6. unused elsewhere.
  final double authLabelGap;

  @override
  State<CountryPhoneField> createState() => _CountryPhoneFieldState();
}

class _CountryPhoneFieldState extends State<CountryPhoneField> {
  final FocusNode _focus = FocusNode();

  PhoneFieldController get controller => widget.controller;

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
    final inAuth = AuthFrameScope.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final selected = controller.selected;
        if (inAuth) return _buildAuth(context, selected);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LocaleKeys.auth_phone_label.tr(),
              style: AppTextStyles.fieldLabel.copyWith(color: AppColors.ink),
            ),
            SizedBox(height: 8.rh),
            Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Container(
                height: 52.rh,
                decoration: AppFieldDecoration.box(),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: controller.options.length > 1
                          ? () => _pick(context)
                          : null,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: EdgeInsetsDirectional.symmetric(
                          horizontal: 12.rw,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            right: BorderSide(color: AppColors.hairline8),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              selected?.flag ?? '🌐',
                              style: TextStyle(fontSize: 20.rf),
                            ),
                            SizedBox(width: 6.rw),
                            Text(
                              selected?.dial ?? '',
                              style: AppTextStyles.fieldText.copyWith(
                                color: AppColors.ink,
                              ),
                            ),
                            if (controller.options.length > 1)
                              Icon(
                                Icons.keyboard_arrow_down,
                                size: 18.rw,
                                color: AppColors.iconGrey,
                              ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: _input(
                        cursorColor: AppColors.primary,
                        style: AppTextStyles.fieldText.copyWith(
                          color: AppColors.ink,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsetsDirectional.symmetric(
                            horizontal: 12.rw,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _input({
    required TextStyle style,
    required Color cursorColor,
    required InputDecoration decoration,
  }) {
    return TextField(
      controller: controller.text,
      focusNode: _focus,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
        LengthLimitingTextInputFormatter(18),
      ],
      onChanged: (_) => widget.onChanged?.call(),
      cursorColor: cursorColor,
      style: style,
      decoration: decoration,
    );
  }

  Widget _buildAuth(BuildContext context, PhoneCountry? selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AuthFieldLabel(label: LocaleKeys.auth_phone_label.tr()),
        SizedBox(height: widget.authLabelGap.ra),
        Directionality(
          textDirection: ui.TextDirection.ltr,
          // the text itself is only one line tall, the whole box takes the tap
          child: GestureDetector(
            onTap: _focus.requestFocus,
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            child: AuthFieldBox(
              focused: _focus.hasFocus,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: controller.options.length > 1
                        ? () => _pick(context)
                        : null,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: EdgeInsetsDirectional.only(
                        start: 16.ra,
                        end: 10.ra,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          right: BorderSide(
                            color: AppColors.black.withAlpha(15),
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            selected?.flag ?? '🌐',
                            style: TextStyle(fontSize: 18.ra),
                          ),
                          SizedBox(width: 6.ra),
                          Text(
                            selected?.dial ?? '',
                            style: AppTextStyles.authFieldText.copyWith(
                              color: AppColors.black,
                            ),
                          ),
                          if (controller.options.length > 1)
                            Icon(
                              Icons.keyboard_arrow_down,
                              size: 18.ra,
                              color: AppColors.black.withAlpha(143),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: 12.ra,
                        end: 20.ra,
                      ),
                      child: _input(
                        cursorColor: AppColors.black,
                        style: AppTextStyles.authFieldText.copyWith(
                          color: AppColors.black,
                        ),
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: LocaleKeys.auth_phone_hint.tr(),
                          hintMaxLines: 1,
                          hintStyle: AppTextStyles.authFieldHint.copyWith(
                            color: AuthColors.hint,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pick(BuildContext context) async {
    final chosen = await showAppSheet<PhoneCountry>(
      context,
      builder: (_) => _CountrySheet(
        options: controller.options,
        selected: controller.selected,
        language: context.locale.languageCode,
      ),
    );
    if (chosen != null) controller.select(chosen);
  }
}

class _CountrySheet extends StatefulWidget {
  const _CountrySheet({
    required this.options,
    required this.selected,
    required this.language,
  });

  final List<PhoneCountry> options;
  final PhoneCountry? selected;
  final String language;

  @override
  State<_CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<_CountrySheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    // filters by name or dial code, like the site's picker
    final q = _query.trim().toLowerCase();
    final shown = widget.options
        .where((c) {
          if (q.isEmpty) return true;
          return c.label(widget.language).toLowerCase().contains(q) ||
              c.dial.contains(q);
        })
        .toList(growable: false);

    return AppSheet(
      title: LocaleKeys.auth_select_country.tr(),
      maxHeightFactor: 0.8,
      header: AppSheetSearchField(
        hint: LocaleKeys.auth_search_country.tr(),
        onChanged: (v) => setState(() => _query = v),
      ),
      child: shown.isEmpty
          ? Padding(
              padding: EdgeInsetsDirectional.all(24.r),
              child: Text(
                LocaleKeys.auth_no_countries.tr(),
                textAlign: TextAlign.center,
                style: AppTextStyles.profileBody.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsetsDirectional.fromSTEB(22.rw, 0, 22.rw, 8.rh),
              itemCount: shown.length,
              separatorBuilder: (_, __) => SizedBox(height: 8.rh),
              itemBuilder: (context, i) {
                final c = shown[i];
                return AppSheetOption(
                  title: c.label(widget.language),
                  selected: c.code == widget.selected?.code,
                  leading: Text(c.flag, style: TextStyle(fontSize: 22.rf)),
                  trailing: Text(
                    c.dial,
                    style: AppTextStyles.profileBody.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, c),
                );
              },
            ),
    );
  }
}
