import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import '../../data/constants/app_assets.dart';
import '../../data/constants/locale_keys.g.dart';
import '../../utils/app_text_styles.dart';
import '../../widgets/auth/auth_button_icon.dart';
import '../../widgets/auth/auth_error_banner.dart';
import '../../widgets/auth/auth_scaffold.dart';
import '../../widgets/auth/auth_style.dart';
import '../../widgets/common/app_button.dart';
import '../../utils/extensions/vm_init_extension.dart';
import '../../widgets/common/app_text_field.dart';
import '../../widgets/common/country_phone_field.dart';
import 'login_vm.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, this.popOnSuccess = false});

  final bool popOnSuccess;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<LoginVm>.reactive(
      viewModelBuilder: () => LoginVm(popOnSuccess: popOnSuccess),
      onViewModelReady: (vm) => runAfterFirstFrame(vm.onInit),
      builder: (context, vm, child) => AuthScaffold(
        headerTitle: LocaleKeys.auth_login_header_title.tr(),
        title: LocaleKeys.auth_login_title.tr(),
        subtitle: LocaleKeys.auth_login_subtitle.tr(),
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
            CountryPhoneField(
              controller: vm.phone,
              authLabelGap: 8,
              onChanged: () => vm.onFieldChanged(''),
            ),
            SizedBox(height: 16.ra),
            AppTextField(
              controller: vm.passwordController,
              label: LocaleKeys.auth_password_label.tr(),
              hint: LocaleKeys.auth_password_hint.tr(),
              obscure: true,
              errorText: vm.fieldError('password'),
              onChanged: vm.onFieldChanged,
              textInputAction: TextInputAction.done,
            ),
            SizedBox(height: 6.ra),
            // at the start: left in English, right in Arabic
            AuthLink(
              label: LocaleKeys.auth_forgot_password.tr(),
              onTap: vm.goToForgotPassword,
              style: AppTextStyles.authForgotLink,
              color: AuthColors.subText.withAlpha(143),
              underline: false,
              verticalPadding: 2,
            ),
            SizedBox(height: 22.ra),
            AppButton(
              label: LocaleKeys.auth_sign_in.tr(),
              icon: const AuthButtonIcon(
                asset: AppAssets.authLogin,
                width: 17,
                height: 18.67,
              ),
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
                    LocaleKeys.auth_no_account.tr(),
                    style: AppTextStyles.authLink.copyWith(
                      color: AuthColors.subText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  AuthLink(
                    label: LocaleKeys.auth_sign_up.tr(),
                    onTap: vm.goToRegister,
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
