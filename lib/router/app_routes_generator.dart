import 'package:flutter/material.dart';

import '../data/constants/locale_keys.g.dart';
import '../data/models/auth/otp_args_model.dart';
import '../data/models/booking/booking_models.dart';
import '../data/models/booking/payment_return_model.dart';
import '../screens/booking/payment_web_view_screen.dart';
import '../data/models/discovery/detail_args_models.dart';
import '../data/models/auth/login_args_model.dart';
import '../screens/booking/booking_screen.dart';
import '../screens/booking/checkout_screen.dart';
import '../screens/booking/booking_success_screen.dart';
import '../screens/bookings/bookings_screen.dart';
import '../screens/bookings/reschedule_screen.dart';
import '../screens/detail/branch_detail_screen.dart';
import '../screens/detail/doctor_detail_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/support/blogs_screen.dart';
import '../screens/support/reviews_screen.dart';
import '../screens/support/static_page_screen.dart';
import '../screens/support/static_pages_content.dart';
import '../screens/tabs/specialities/specialities_screen.dart';
import '../screens/support/careers_screen.dart';
import '../screens/support/job_apply_screen.dart';
import '../screens/support/job_detail_screen.dart';
import '../data/models/support/support_models.dart';
import '../screens/support/contact_us_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/language_selection_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/otp_verification_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/reset_password_screen.dart';
import '../screens/shell/shell_screen.dart';
import '../screens/splash/splash_screen.dart';
import 'app_routes.dart';

class AppRoutesGenerator {
  AppRoutesGenerator._();

  static Route<dynamic> generate(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _page(settings, const SplashScreen());

      case AppRoutes.languageSelection:
        return _page(settings, const LanguageSelectionScreen());

      case AppRoutes.login:
        final loginArgs = settings.arguments;
        return _page(
          settings,
          LoginScreen(
            popOnSuccess: loginArgs is LoginArgsModel && loginArgs.popOnSuccess,
          ),
        );

      case AppRoutes.register:
        return _page(settings, const RegisterScreen());

      case AppRoutes.otpVerification:
        final args = settings.arguments;
        if (args is! OtpArgsModel) return _unknown(settings);
        return _page(settings, OtpVerificationScreen(args: args));

      case AppRoutes.forgotPassword:
        return _page(settings, const ForgotPasswordScreen());

      case AppRoutes.resetPassword:
        final args = settings.arguments;
        if (args is! ResetPasswordArgsModel) return _unknown(settings);
        return _page(settings, ResetPasswordScreen(args: args));

      case AppRoutes.shell:
        return _page(settings, const ShellScreen());

      case AppRoutes.doctorDetail:
        final args = settings.arguments;
        if (args is! IdArgsModel) return _unknown(settings);
        return _page(settings, DoctorDetailScreen(args: args));

      case AppRoutes.paymentPage:
        final args = settings.arguments;
        if (args is! PaymentPageArgsModel) return _unknown(settings);
        return _page(settings, PaymentWebViewScreen(args: args));

      case AppRoutes.branchDetail:
        final args = settings.arguments;
        if (args is! IdArgsModel) return _unknown(settings);
        return _page(settings, BranchDetailScreen(args: args));

      case AppRoutes.serviceDetail:
        // a tapped service opens the specialities page on that service
        final args = settings.arguments;
        if (args is! IdArgsModel) return _unknown(settings);
        return _page(
          settings,
          SpecialitiesScreen(initialMainServiceId: args.id),
        );

      case AppRoutes.booking:
        final args = settings.arguments;
        if (args is! BookingArgsModel) return _unknown(settings);
        return _page(settings, BookingScreen(args: args));

      case AppRoutes.checkout:
        final args = settings.arguments;
        if (args is! CheckoutArgsModel) return _unknown(settings);
        return _page(settings, CheckoutScreen(args: args));

      case AppRoutes.bookingSuccess:
        final args = settings.arguments;
        if (args is! BookingSuccessArgsModel) return _unknown(settings);
        return _page(settings, BookingSuccessScreen(args: args));

      case AppRoutes.bookings:
        return _page(settings, const BookingsScreen());

      case AppRoutes.reschedule:
        final args = settings.arguments;
        if (args is! RescheduleArgsModel) return _unknown(settings);
        return _page(settings, RescheduleScreen(args: args));

      case AppRoutes.profile:
        return _page(settings, const ProfileScreen());

      case AppRoutes.contactUs:
        return _page(settings, const ContactUsScreen());

      case AppRoutes.careers:
        return _page(settings, const CareersScreen());

      case AppRoutes.jobDetail:
        final args = settings.arguments;
        if (args is! SlugArgsModel) return _unknown(settings);
        return _page(settings, JobDetailScreen(args: args));

      case AppRoutes.jobApply:
        final args = settings.arguments;
        if (args is! JobDataModel) return _unknown(settings);
        return _page(settings, JobApplyScreen(job: args));

      case AppRoutes.blogs:
        return _page(settings, const BlogsScreen());

      case AppRoutes.specialities:
        return _page(settings, const SpecialitiesScreen());

      case AppRoutes.aboutUs:
        return _page(
          settings,
          const StaticPageScreen(
            titleKey: LocaleKeys.about_page_title,
            blocks: aboutBlocks,
          ),
        );

      case AppRoutes.reviews:
        return _page(settings, const ReviewsScreen());

      case AppRoutes.privacyPolicy:
        return _page(
          settings,
          const StaticPageScreen(
            titleKey: LocaleKeys.privacy_page_title,
            blocks: privacyBlocks,
          ),
        );

      case AppRoutes.terms:
        return _page(
          settings,
          const StaticPageScreen(
            titleKey: LocaleKeys.terms_page_title,
            blocks: termsBlocks,
          ),
        );

      default:
        return _unknown(settings);
    }
  }

  static MaterialPageRoute<dynamic> _page(
    RouteSettings settings,
    Widget child,
  ) =>
      MaterialPageRoute<dynamic>(settings: settings, builder: (_) => child);

  static MaterialPageRoute<dynamic> _unknown(RouteSettings settings) =>
      MaterialPageRoute<dynamic>(
        settings: settings,
        builder: (_) => const Scaffold(body: Center(child: Text('404'))),
      );
}
