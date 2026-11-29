import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../data/constants/locale_keys.g.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/auth/auth_error_banner.dart';
import '../../widgets/auth/auth_scaffold.dart';
import '../../widgets/auth/auth_style.dart';
import '../../widgets/auth/auth_select_field.dart';
import '../../widgets/common/app_button.dart';
import '../../utils/extensions/vm_init_extension.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/country_phone_field.dart';
import '../../widgets/sheet/app_sheet.dart';
import 'register_vm.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final language = context.locale.languageCode;

    return ViewModelBuilder<RegisterVm>.reactive(
      viewModelBuilder: RegisterVm.new,
      onViewModelReady: (vm) => runAfterFirstFrame(vm.onInit),
      builder: (context, vm, child) => AuthScaffold(
        title: LocaleKeys.auth_register_title.tr(),
        subtitle: LocaleKeys.auth_register_subtitle.tr(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (vm.validationKey != null) ...[
              AuthErrorBanner(message: vm.validationKey!.tr()),
              SizedBox(height: 14.ra),
            ] else if (vm.errorMessage != null) ...[
              AuthErrorBanner(message: vm.errorMessage!),
              SizedBox(height: 14.ra),
            ],
            // first and last name side by side, as on the website
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: vm.firstNameController,
                    authLabelGap: 8,
                    label: LocaleKeys.auth_first_name_label.tr(),
                    hint: LocaleKeys.auth_first_name_hint.tr(),
                    errorText: vm.fieldError('first_name'),
                    onChanged: vm.onFieldChanged,
                    textInputAction: TextInputAction.next,
                  ),
                ),
                SizedBox(width: 12.ra),
                Expanded(
                  child: AppTextField(
                    controller: vm.lastNameController,
                    authLabelGap: 8,
                    label: LocaleKeys.auth_last_name_label.tr(),
                    hint: LocaleKeys.auth_last_name_hint.tr(),
                    errorText: vm.fieldError('last_name'),
                    onChanged: vm.onFieldChanged,
                    textInputAction: TextInputAction.next,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.ra),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AuthSelectField<int>(
                    label: LocaleKeys.auth_id_type_label.tr(),
                    hint: LocaleKeys.auth_id_type_hint.tr(),
                    value: vm.idType?.value,
                    options: vm.idTypes
                        .map(
                          (type) => SheetOption<int>(
                            value: type.value,
                            label: type.label(language),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: (value) => vm.setIdType(
                      vm.idTypes.firstWhere((type) => type.value == value),
                    ),
                  ),
                ),
                SizedBox(width: 12.ra),
                Expanded(
                  child: AppTextField(
                    controller: vm.idNumberController,
                    label: LocaleKeys.auth_id_number_label.tr(),
                    hint: LocaleKeys.auth_id_number_hint.tr(),
                    errorText: vm.fieldError('citizen_id_number'),
                    onChanged: vm.onFieldChanged,
                    textInputAction: TextInputAction.next,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.ra),
            CountryPhoneField(
              controller: vm.phone,
              onChanged: () => vm.onFieldChanged(''),
            ),
            SizedBox(height: 16.ra),
            AppTextField(
              controller: vm.passwordController,
              label: LocaleKeys.auth_password_label.tr(),
              hint: LocaleKeys.auth_password_create_hint.tr(),
              obscure: true,
              errorText: vm.fieldError('password'),
              onChanged: vm.onFieldChanged,
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: 24.ra),
            AppButton(
              label: LocaleKeys.auth_create_account.tr(),
              isLoading: vm.isBusy,
              onPressed: vm.canSubmit ? vm.submit : null,
            ),
            SizedBox(height: 16.ra),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6.ra,
                children: [
                  Text(
                    LocaleKeys.auth_have_account.tr(),
                    style: AppTextStyles.authLink.copyWith(
                      color: AuthColors.subText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  AuthLink(
                    label: LocaleKeys.auth_sign_in.tr(),
                    onTap: vm.goToLogin,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
