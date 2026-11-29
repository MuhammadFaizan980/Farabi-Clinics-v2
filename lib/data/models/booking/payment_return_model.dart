/// where a payment gateway sent the patient when it was done with them
enum PaymentReturnType { success, cancel, failure }

/// the gateway's return address, recognised by the payment web view. the api
/// sends the patient back to the website:
/// `.../checkout/{success|cancel|failure}?pending_booking_id=..`
class PaymentReturnModel {
  const PaymentReturnModel({required this.type, this.tranRef});

  final PaymentReturnType type;

  /// forwarded to the confirm call when the address carries one
  final String? tranRef;

  bool get isSuccess => type == PaymentReturnType.success;

  /// null for every address that is not the return of [pendingBookingId]. any
  /// host is accepted: it differs between the test and live websites, and the
  /// pending booking id is what ties the address to this payment
  static PaymentReturnModel? parse(String url, int pendingBookingId) {
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }

    final segments = uri.pathSegments.where((part) => part.isNotEmpty).toList();
    if (segments.length < 2 || segments[segments.length - 2] != 'checkout') {
      return null;
    }

    final query = uri.queryParameters;
    if (query['pending_booking_id'] != '$pendingBookingId') return null;

    for (final type in PaymentReturnType.values) {
      if (type.name == segments.last) {
        return PaymentReturnModel(type: type, tranRef: query['tran_ref']);
      }
    }
    return null;
  }
}

/// what the payment web view needs
class PaymentPageArgsModel {
  const PaymentPageArgsModel({
    required this.url,
    required this.pendingBookingId,
  });

  final String url;
  final int pendingBookingId;
}
