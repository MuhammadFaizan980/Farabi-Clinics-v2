import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../data/constants/locale_keys.g.dart';
import '../../data/models/booking/payment_return_model.dart';
import '../../utils/color/app_colors.dart';
import '../../utils/launcher.dart';
import '../../widgets/common/app_state_views.dart';
import '../../widgets/more/more_header.dart';

/// the gateway's payment page inside the app, as in the previous Farabi app:
/// every address the page goes to is watched, and the screen closes itself on
/// the gateway's return address with a [PaymentReturnModel]. closing it by hand
/// pops with nothing.
class PaymentWebViewScreen extends StatefulWidget {
  const PaymentWebViewScreen({super.key, required this.args});

  final PaymentPageArgsModel args;

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  int _progress = 0;
  bool _failed = false;

  /// the return address can be reported more than once; the screen pops once
  bool _returned = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: _onNavigationRequest,
          // backstops for redirects that raise no navigation request
          onPageStarted: _finishOnReturn,
          onUrlChange: (change) => _finishOnReturn(change.url),
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress);
          },
          onWebResourceError: (error) {
            if ((error.isForMainFrame ?? false) && !_returned && mounted) {
              setState(() => _failed = true);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.args.url));
  }

  /// closes the screen if [url] is the return address, and says whether it was
  bool _finishOnReturn(String? url) {
    final result = url == null
        ? null
        : PaymentReturnModel.parse(url, widget.args.pendingBookingId);
    if (result == null) return false;
    if (!_returned && mounted) {
      _returned = true;
      Navigator.of(context).pop(result);
    }
    return true;
  }

  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    // the return page is the website's; the app takes over instead
    if (_finishOnReturn(request.url)) return NavigationDecision.prevent;

    final scheme = Uri.tryParse(request.url)?.scheme;
    if (scheme == null ||
        const {'https', 'http', 'about', 'data', 'blob'}.contains(scheme)) {
      return NavigationDecision.navigate;
    }
    // a link into a bank or wallet app
    openUrl(request.url);
    return NavigationDecision.prevent;
  }

  void _retry() {
    setState(() => _failed = false);
    _controller.loadRequest(Uri.parse(widget.args.url));
  }

  @override
  void dispose() {
    // leave nothing of the payment session behind
    _controller.clearCache();
    _controller.clearLocalStorage();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          MoreHeader(
            title: LocaleKeys.checkout_payment_title.tr(),
            onBack: () => Navigator.of(context).maybePop(),
          ),
          if (_progress < 100 && !_failed)
            LinearProgressIndicator(
              value: _progress / 100,
              minHeight: 2,
              color: AppColors.primary,
              backgroundColor: AppColors.white,
            ),
          Expanded(
            child: _failed
                ? AppErrorView(
                    message: LocaleKeys.checkout_payment_open_failed.tr(),
                    retryLabel: LocaleKeys.common_retry.tr(),
                    onRetry: _retry,
                  )
                : SafeArea(
                    top: false,
                    child: WebViewWidget(controller: _controller),
                  ),
          ),
        ],
      ),
    );
  }
}
