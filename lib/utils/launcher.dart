import 'package:url_launcher/url_launcher.dart';

/// opens the phone dialler for [phone]; a number that cannot be launched is
/// ignored rather than throwing
Future<void> dial(String phone) async {
  final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
  if (cleaned.isEmpty) return;
  final uri = Uri(scheme: 'tel', path: cleaned);
  if (await canLaunchUrl(uri)) await launchUrl(uri);
}

/// opens a web address (a payment page, a job-description file) outside the
/// app and says whether it opened. it launches directly: canLaunchUrl answers
/// false on Android 11+ for anything the manifest does not declare.
Future<bool> openUrl(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.hasScheme) return false;
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
