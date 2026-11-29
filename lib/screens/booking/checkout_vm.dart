import 'package:flutter/widgets.dart';

import '../../app_di.dart';
import '../../data/auth_session.dart';
import '../../data/base/app_base_vm.dart';
import '../../data/constants/locale_keys.g.dart';
import '../../data/constants/payment_methods.dart';
import '../../data/models/booking/booking_models.dart';
import '../../data/models/booking/payment_return_model.dart';
import '../../repos/booking/checkout_repo.dart';
import '../../router/app_navigator.dart';
import '../../router/app_routes.dart';

/// the "Review & Pay" page: prices the booking, applies a promo code or STC
/// Qitaf points, lists the payment methods the api offers, and places the
/// booking. the booking page hands it the doctor, service, branch, date and
/// time; nothing here is computed locally except the Qitaf deduction.
class CheckoutVm extends AppBaseVm {
  // ignore_for_file: prefer_initializing_formals
  CheckoutVm(
    this.args, {
    Future<PaymentReturnModel?> Function(PaymentPageArgsModel page) openPage =
        _showPaymentPage,
    Duration confirmRetryDelay = const Duration(seconds: 2),
  }) : _openPage = openPage,
       _confirmRetryDelay = confirmRetryDelay;

  /// both are only replaced by tests
  final Future<PaymentReturnModel?> Function(PaymentPageArgsModel page)
  _openPage;
  final Duration _confirmRetryDelay;

  /// completes when the payment page closes: with the gateway's return, or with
  /// nothing when the patient closed it
  static Future<PaymentReturnModel?> _showPaymentPage(
    PaymentPageArgsModel page,
  ) async {
    final result = await AppNavigator.push<Object?>(
      AppRoutes.paymentPage,
      arguments: page,
    );
    return result is PaymentReturnModel ? result : null;
  }

  bool _pageOpen = false;

  final CheckoutArgsModel args;

  final TextEditingController couponController = TextEditingController();
  final TextEditingController qitafMobileController = TextEditingController();
  final TextEditingController qitafOtpController = TextEditingController();
  final TextEditingController qitafAmountController = TextEditingController();

  CheckoutContextDataModel? _context;
  List<PaymentGatewayDataModel> _gateways = const [];
  String? _gatewaySlug;

  String? _coupon;
  String? _couponError;
  bool _applyingCoupon = false;

  QitafStatusModel _qitaf = const QitafStatusModel();
  QitafRedemptionModel? _redemption;
  bool _qitafCodeSent = false;
  bool _qitafBusy = false;
  String? _qitafError;

  bool _paying = false;
  PendingBookingDataModel? _pending;
  String? _payError;

  Future<void> onInit() async {
    final mobile = AppDi.locator<AuthSession>().patient?.mobile;
    if (mobile != null) qitafMobileController.text = mobile;

    setBusy(true);
    clearFailure(notify: false);

    final (context, gateways, qitaf) = await (
      _loadContext(),
      repo<CheckoutRepo>().gateways(),
      repo<CheckoutRepo>().qitafStatus(),
    ).wait;

    setBusy(false);
    if (!context) return;

    if (gateways.success) {
      _gateways = gateways.data ?? const [];
      if (_gateways.isNotEmpty) _gatewaySlug = _gateways.first.slug;
    }
    if (qitaf.success && qitaf.data != null) {
      _qitaf = qitaf.data!;
      _redemption = _qitaf.redemption;
    }
    notifyListeners();
  }

  /// prices the booking, optionally with the applied coupon; a bad coupon
  /// leaves the previous pricing in place and reports on the coupon input
  Future<bool> _loadContext({String? coupon, bool isCouponTry = false}) async {
    final response = await repo<CheckoutRepo>().context(
      doctorId: args.doctor.id,
      serviceId: args.serviceId,
      branchId: args.branchId,
      date: args.date,
      time: args.time,
      couponCode: coupon ?? _coupon,
    );

    if (!response.success || response.data == null) {
      if (isCouponTry) {
        _couponError =
            response.fieldErrors['coupon_code']?.first ??
            response.message ??
            LocaleKeys.errors_unexpected;
      } else {
        captureFailure(response, notify: false);
      }
      return false;
    }
    _context = response.data;
    return true;
  }

  Future<void> applyCoupon() async {
    final code = couponController.text.trim();
    if (code.isEmpty || _applyingCoupon) return;

    _applyingCoupon = true;
    _couponError = null;
    notifyListeners();

    final ok = await _loadContext(coupon: code, isCouponTry: true);
    if (ok) _coupon = code;

    _applyingCoupon = false;
    notifyListeners();
  }

  Future<void> removeCoupon() async {
    _coupon = null;
    _couponError = null;
    couponController.clear();
    notifyListeners();
    await _loadContext();
    notifyListeners();
  }

  void selectGateway(String slug) {
    if (_pending == null) _payError = null;
    _gatewaySlug = slug;
    notifyListeners();
  }

  // ---- Qitaf ---------------------------------------------------------------

  Future<void> sendQitafCode() async {
    final mobile = qitafMobileController.text.trim();
    if (mobile.isEmpty || _qitafBusy) return;

    _qitafBusy = true;
    _qitafError = null;
    notifyListeners();

    final response = await repo<CheckoutRepo>().qitafSendCode(mobile);
    _qitafBusy = false;
    if (response.success) {
      _qitafCodeSent = true;
    } else {
      _qitafError = response.message ?? LocaleKeys.errors_unexpected;
    }
    notifyListeners();
  }

  /// a whole number from 1 to the bill's whole riyals, as the api requires
  Future<void> redeemQitaf() async {
    final otp = qitafOtpController.text.trim();
    final amount = int.tryParse(qitafAmountController.text.trim());
    final max = (_context?.totalValue ?? 0).floor();
    if (_qitafBusy) return;
    if (otp.isEmpty || amount == null || amount < 1 || amount > max) {
      _qitafError = LocaleKeys.checkout_qitaf_amount_invalid;
      notifyListeners();
      return;
    }

    _qitafBusy = true;
    _qitafError = null;
    notifyListeners();

    final response = await repo<CheckoutRepo>().qitafRedeem(
      mobile: qitafMobileController.text.trim(),
      otp: otp,
      amount: amount,
    );
    _qitafBusy = false;
    if (response.success && response.data != null) {
      _redemption = QitafRedemptionModel(
        id: response.data!.id,
        amount: response.data!.amount ?? amount.toDouble(),
      );
      _qitafCodeSent = false;
      qitafOtpController.clear();
    } else {
      _qitafError = response.message ?? LocaleKeys.errors_unexpected;
    }
    notifyListeners();
  }

  Future<void> removeQitaf() async {
    final redemption = _redemption;
    if (redemption == null || _qitafBusy) return;

    _qitafBusy = true;
    notifyListeners();
    final response = await repo<CheckoutRepo>().qitafRemove(redemption.id);
    _qitafBusy = false;
    if (response.success) {
      _redemption = null;
    } else {
      _qitafError = response.message ?? LocaleKeys.errors_unexpected;
    }
    notifyListeners();
  }

  // ---- pay -----------------------------------------------------------------

  /// the website's rule: a free booking is `free`, a bill fully covered by
  /// Qitaf is `cash`, otherwise the chosen method
  String get _paymentMethod {
    final total = _context?.totalValue ?? 0;
    if (total == 0) return 'free';
    if (_redeemed >= total) return 'cash';
    return PaymentMethods.forSlug(_gatewaySlug ?? 'cash');
  }

  Future<void> pay() async {
    final checkout = _context;
    if (checkout == null || _paying) return;

    _paying = true;
    _payError = null;
    notifyListeners();

    // re-check the slot right before paying, someone may have taken it
    final stillOk = await _loadContext();
    if (disposed) return;
    final fresh = _context;
    if (!stillOk || fresh == null || !fresh.appointment.slotAvailable) {
      _paying = false;
      _payError = _slotKey(fresh);
      notifyListeners();
      return;
    }

    final response = await repo<CheckoutRepo>().createBooking(
      CreateBookingRequestModel(
        branchId: args.branchId,
        doctorId: args.doctor.id,
        // taken verbatim from checkout-context, never computed locally
        bookingStartTime: fresh.appointment.bookingStart,
        bookingEndTime: fresh.appointment.bookingEnd,
        serviceId: args.serviceId,
        paymentMethod: _paymentMethod,
        couponCode: _coupon,
        qitafRedemptionId: _redemption?.id,
      ),
    );

    if (disposed) return;
    _paying = false;
    if (!response.success || response.data == null) {
      _payError = response.message ?? LocaleKeys.errors_unexpected;
      notifyListeners();
      return;
    }

    final result = response.data!;
    if (result.needsGateway) {
      // card / BNPL: the payment page opens inside the app and its return
      // address leads back here
      _pending = result.pending;
      notifyListeners();
      await openPaymentPage();
      return;
    }

    await AppNavigator.replaceWith(
      AppRoutes.bookingSuccess,
      arguments: BookingSuccessArgsModel(booking: result.booking!),
    );
  }

  /// opens the gateway's page for the pending booking inside the app (or opens
  /// it again, for the same booking), then asks the api what came of it. the
  /// patient is never asked whether they paid
  Future<void> openPaymentPage() async {
    final pending = _pending;
    if (pending == null || _pageOpen || _paying || disposed) return;

    final url = pending.redirectUrl;
    if (url == null || url.isEmpty) {
      _payError = LocaleKeys.checkout_payment_open_failed;
      notifyListeners();
      return;
    }

    _payError = null;
    notifyListeners();

    final PaymentReturnModel? result;
    _pageOpen = true;
    try {
      result = await _openPage(
        PaymentPageArgsModel(
          url: url,
          pendingBookingId: pending.pendingBookingId,
        ),
      );
    } finally {
      _pageOpen = false;
    }
    if (disposed) return;
    await _settle(pending, result);
  }

  /// the return address only says where the gateway sent the patient; whether
  /// there is a booking is the api's answer, asked up to five times like the
  /// website does
  Future<void> _settle(
    PendingBookingDataModel pending,
    PaymentReturnModel? result,
  ) async {
    _paying = true;
    _payError = null;
    notifyListeners();

    // a page that was only closed gets one look, in case the payment went
    // through before the gateway could send the patient back
    final attempts = result == null ? 1 : 5;
    String? reason;
    try {
      for (var attempt = 0; attempt < attempts && !disposed; attempt++) {
        final response = await repo<CheckoutRepo>().confirmPendingBooking(
          pending.pendingBookingId,
          tranRef: result?.tranRef,
        );
        if (disposed) return;
        final confirmation = response.success ? response.data : null;
        if (confirmation != null && confirmation.isCompleted) {
          _paying = false;
          await AppNavigator.replaceWith(
            AppRoutes.bookingSuccess,
            arguments: BookingSuccessArgsModel(booking: confirmation.booking!),
          );
          return;
        }
        if (confirmation != null && confirmation.isOver) {
          // nothing was booked, so paying can start again
          _pending = null;
          _payError = LocaleKeys.checkout_payment_failed;
          return;
        }
        // the api client signs the user out on a 401
        if (response.isUnauthorised) return;
        // only the last answer counts, and only a validation message is
        // written for the patient (a server fault carries internal text)
        reason = response.isValidationError ? response.message : null;
        if (attempt < attempts - 1) {
          await Future<void>.delayed(_confirmRetryDelay);
        }
      }
      // still waiting: the pending booking is kept, so it cannot be paid twice.
      // the server's own words when it gave any (the transport codes are not
      // sentences)
      _payError = (reason != null && reason.contains(' '))
          ? reason
          : (result?.isSuccess ?? false)
          ? LocaleKeys.checkout_payment_not_confirmed
          : LocaleKeys.checkout_payment_incomplete;
    } finally {
      _paying = false;
      if (!disposed) notifyListeners();
    }
  }

  String _slotKey(CheckoutContextDataModel? checkout) {
    switch (checkout?.appointment.unavailableReason) {
      case 'outside_schedule':
        return LocaleKeys.booking_reason_outside_schedule;
      case 'past_time':
        return LocaleKeys.booking_reason_past_time;
      default:
        return LocaleKeys.booking_slot_unavailable;
    }
  }

  @override
  void dispose() {
    couponController.dispose();
    qitafMobileController.dispose();
    qitafOtpController.dispose();
    qitafAmountController.dispose();
    super.dispose();
  }

  /// getters/setters below this line...

  CheckoutContextDataModel? get checkout => _context;
  List<PaymentGatewayDataModel> get gateways => _gateways;
  String? get gatewaySlug => _gatewaySlug;
  String? get appliedCoupon => _coupon;
  String? get couponError => _couponError;
  bool get applyingCoupon => _applyingCoupon;
  bool get qitafEnabled => _qitaf.enabled;
  QitafRedemptionModel? get redemption => _redemption;
  bool get qitafCodeSent => _qitafCodeSent;
  bool get qitafBusy => _qitafBusy;
  String? get qitafError => _qitafError;
  bool get paying => _paying;
  PendingBookingDataModel? get pending => _pending;
  String? get payError => _payError;

  double get _redeemed => _redemption?.amount ?? 0;

  /// what is left to pay after Qitaf points
  double get payable {
    final total = _context?.totalValue ?? 0;
    final left = total - _redeemed;
    return left < 0 ? 0 : left;
  }

  bool get canPay => _context != null && !_paying && _pending == null;
}
