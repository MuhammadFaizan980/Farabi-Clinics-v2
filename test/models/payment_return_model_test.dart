import 'package:farabi_booking_app/data/models/booking/payment_return_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const site = 'https://v2.farabiclinics.com';

  PaymentReturnModel? parse(String url) => PaymentReturnModel.parse(url, 72);

  test('recognises the cancel return seen from Tabby on the website', () {
    final result =
        parse('$site/en/checkout/cancel?payment_id=abc&pending_booking_id=72');

    expect(result?.type, PaymentReturnType.cancel);
    expect(result?.tranRef, isNull);
  });

  test('recognises success and failure, in either language or none', () {
    expect(
      parse('$site/ar/checkout/success?pending_booking_id=72')?.isSuccess,
      isTrue,
    );
    expect(
      parse('$site/checkout/failure/?pending_booking_id=72')?.type,
      PaymentReturnType.failure,
    );
  });

  test('keeps the transaction reference', () {
    expect(
      parse('$site/en/checkout/success?pending_booking_id=72&tran_ref=T1')
          ?.tranRef,
      'T1',
    );
  });

  test('ignores every other address', () {
    for (final url in [
      // the gateway's own pages
      'https://checkout.tabby.sa/auth?sessionId=1',
      'https://checkout.tabby.sa/checkout/success',
      // another booking
      '$site/en/checkout/success?pending_booking_id=71',
      // the website's checkout page itself
      '$site/en/checkout?pending_booking_id=72',
      '$site/en/checkout/other?pending_booking_id=72',
      // an app link is not a web address
      'tabby://checkout/success?pending_booking_id=72',
      'not a url',
    ]) {
      expect(parse(url), isNull, reason: url);
    }
  });
}
