import 'package:farabi_booking_app/app_di.dart';
import 'package:farabi_booking_app/data/auth_session.dart';
import 'package:farabi_booking_app/data/base/app_base_model.dart';
import 'package:farabi_booking_app/data/constants/locale_keys.g.dart';
import 'package:farabi_booking_app/data/models/booking/booking_models.dart';
import 'package:farabi_booking_app/data/models/booking/payment_return_model.dart';
import 'package:farabi_booking_app/data/models/discovery/discovery_models.dart';
import 'package:farabi_booking_app/data/network/api_response_model.dart';
import 'package:farabi_booking_app/repos/booking/checkout_repo.dart';
import 'package:farabi_booking_app/screens/booking/checkout_vm.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_checkout_repo.dart';
import '../helpers/fakes.dart';

const _args = CheckoutArgsModel(
  doctor: DoctorDataModel(id: 3, names: LocalisedName(name: 'Dr Test')),
  serviceId: 19,
  branchId: 8,
  date: '2026-11-19',
  time: '10:00:00',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCheckoutRepo repo;

  Future<CheckoutVm> boot({
    bool available = true,
    String? reason,
    double total = 45,
    bool qitaf = false,
  }) async {
    await AppDi.reset();
    final session = AuthSession(FakeLocalData());
    await session.restore();
    await session.setToken('tok');
    repo = FakeCheckoutRepo(
      fakeContext(available: available, reason: reason, total: total),
    )..qitafOn = qitaf;
    AppDi.locator
      ..registerSingleton<AuthSession>(session)
      ..registerSingleton<AppBaseModel>(AppBaseModel())
      ..registerSingleton<CheckoutRepo>(repo);
    final vm = CheckoutVm(_args);
    await vm.onInit();
    return vm;
  }

  tearDown(() => AppDi.reset());

  test('loads the price, the payment methods and the first one is chosen',
      () async {
    final vm = await boot();
    expect(vm.checkout?.totalValue, 45);
    expect(vm.gateways, hasLength(2));
    expect(vm.gatewaySlug, 'cash');
  });

  test('pay re-checks the slot, then books with the context window', () async {
    final vm = await boot();
    final before = repo.contextCalls;

    await vm.pay();

    expect(repo.contextCalls, before + 1);
    expect(repo.createCalls, 1);
    expect(repo.lastRequest?.bookingStartTime, '2026-11-19 10:00:00');
    expect(repo.lastRequest?.paymentMethod, 'cash');
  });

  test('a slot lost before paying stops the booking with its reason',
      () async {
    final vm = await boot();
    repo.contextResult = fakeContext(available: false, reason: 'past_time');

    await vm.pay();

    expect(repo.createCalls, 0);
    expect(vm.payError, LocaleKeys.booking_reason_past_time);
  });

  test('an unknown unavailable reason falls back to the generic message',
      () async {
    final vm = await boot();
    repo.contextResult = fakeContext(available: false, reason: 'something');
    await vm.pay();
    expect(vm.payError, LocaleKeys.booking_slot_unavailable);
  });

  test('a free booking is sent as free', () async {
    final vm = await boot(total: 0);
    await vm.pay();
    expect(repo.lastRequest?.paymentMethod, 'free');
  });

  test('a bad promo code reports on the coupon field and keeps the price',
      () async {
    final vm = await boot();
    repo.badCoupon = 'BOGUS';
    vm.couponController.text = 'BOGUS';

    await vm.applyCoupon();

    expect(vm.couponError, 'This coupon code is not valid.');
    expect(vm.appliedCoupon, isNull);
    expect(vm.checkout?.totalValue, 45);
  });

  test('a good promo code is applied and sent with the booking', () async {
    final vm = await boot();
    vm.couponController.text = 'SAVE10';

    await vm.applyCoupon();
    expect(vm.appliedCoupon, 'SAVE10');

    await vm.pay();
    expect(repo.lastRequest?.couponCode, 'SAVE10');
  });

  test('qitaf only shows when the api turns it on', () async {
    expect((await boot()).qitafEnabled, isFalse);
    expect((await boot(qitaf: true)).qitafEnabled, isTrue);
  });

  test('qitaf points reduce what is payable and ride along with the booking',
      () async {
    final vm = await boot(qitaf: true);
    vm.qitafOtpController.text = '123456';
    vm.qitafAmountController.text = '20';

    await vm.redeemQitaf();

    expect(vm.redemption?.id, 77);
    expect(vm.payable, 25);

    await vm.pay();
    expect(repo.lastRequest?.qitafRedemptionId, 77);
    expect(repo.lastRequest?.paymentMethod, 'cash');
  });

  test('qitaf covering the whole bill is paid as cash', () async {
    final vm = await boot(qitaf: true);
    await vm.selectGatewayForTest('paytabs');
    vm.qitafOtpController.text = '123456';
    vm.qitafAmountController.text = '45';
    await vm.redeemQitaf();

    await vm.pay();
    expect(repo.lastRequest?.paymentMethod, 'cash');
  });

  test('a qitaf amount above the bill is rejected before any request',
      () async {
    final vm = await boot(qitaf: true);
    vm.qitafOtpController.text = '123456';
    vm.qitafAmountController.text = '999';

    await vm.redeemQitaf();

    expect(vm.redemption, isNull);
    expect(vm.qitafError, LocaleKeys.checkout_qitaf_amount_invalid);
  });

  group('a payment that needs the gateway', () {
    const pending = PendingBookingDataModel(
      pendingBookingId: 5,
      redirectUrl: 'https://pay.example.test/5',
    );
    const success = PaymentReturnModel(type: PaymentReturnType.success);
    const cancel = PaymentReturnModel(type: PaymentReturnType.cancel);
    const stillWaiting = ApiResponseModel(
      success: true,
      data: BookingConfirmationDataModel(status: 'pending'),
    );

    /// pays by gateway; the payment page "closes" with [returns]
    Future<(CheckoutVm, List<PaymentPageArgsModel>)> payByGateway({
      PaymentReturnModel? returns,
      ApiResponseModel<BookingConfirmationDataModel> answer = stillWaiting,
    }) async {
      await boot();
      repo
        ..pendingResult = pending
        ..confirmResult = answer;
      final opened = <PaymentPageArgsModel>[];
      final vm = CheckoutVm(
        _args,
        openPage: (page) async {
          opened.add(page);
          return returns;
        },
        confirmRetryDelay: Duration.zero,
      );
      await vm.onInit();
      await vm.pay();
      return (vm, opened);
    }

    test('opens the gateway page for the pending booking', () async {
      final (_, opened) = await payByGateway();

      expect(opened.single.url, pending.redirectUrl);
      expect(opened.single.pendingBookingId, 5);
    });

    test('a success return is checked with the api, up to five times',
        () async {
      final (vm, _) = await payByGateway(returns: success);

      expect(repo.confirmCalls, 5);
      expect(vm.paying, isFalse);
      expect(vm.pending, same(pending));
      expect(vm.payError, LocaleKeys.checkout_payment_not_confirmed);
    });

    test('closing the page by hand gets one check and keeps the booking',
        () async {
      final (vm, opened) = await payByGateway();

      expect(repo.confirmCalls, 1);
      expect(vm.payError, LocaleKeys.checkout_payment_incomplete);
      // the same booking is continued, never a second one
      expect(vm.canPay, isFalse);
      await vm.openPaymentPage();
      expect(opened, hasLength(2));
      expect(repo.createCalls, 1);
    });

    for (final status in ['failed', 'expired']) {
      test('a $status answer drops the booking so paying can start again',
          () async {
        final (vm, _) = await payByGateway(
          returns: cancel,
          answer: ApiResponseModel(
            success: true,
            data: BookingConfirmationDataModel(status: status),
          ),
        );

        expect(repo.confirmCalls, 1);
        expect(vm.pending, isNull);
        expect(vm.paying, isFalse);
        expect(vm.payError, LocaleKeys.checkout_payment_failed);
      });
    }

    test('forwards the return address reference to the confirm call',
        () async {
      await payByGateway(
        returns: const PaymentReturnModel(
          type: PaymentReturnType.success,
          tranRef: 'TST123',
        ),
      );

      expect(repo.lastTranRef, 'TST123');
    });

    test('shows a validation message, never a server fault', () async {
      final (declined, _) = await payByGateway(
        returns: success,
        answer: const ApiResponseModel(
          success: false,
          statusCode: 422,
          messages: ['The payment was declined.'],
        ),
      );
      expect(declined.payError, 'The payment was declined.');

      final (fault, _) = await payByGateway(
        returns: success,
        answer: const ApiResponseModel(
          success: false,
          statusCode: 500,
          messages: ['No Revenue account is configured.'],
        ),
      );
      expect(fault.payError, LocaleKeys.checkout_payment_not_confirmed);
    });
  });
}

extension on CheckoutVm {
  Future<void> selectGatewayForTest(String slug) async => selectGateway(slug);
}
