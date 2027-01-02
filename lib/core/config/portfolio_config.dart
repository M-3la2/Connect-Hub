import 'package:flutter/foundation.dart';

/// Central configuration for public portfolio websites.
/// All portfolio URLs must be generated from this single constant.
class PortfolioConfig {
  static const String _customDomain = String.fromEnvironment('CUSTOM_DOMAIN');
  static const String _defaultHostedUrl = 'https://connecthub-hub-2026.web.app';

  /// Base URL where portfolios are hosted.
  /// Pass `--dart-define=CUSTOM_DOMAIN=https://connecthub.dev` at build time
  /// to switch all portfolio links, QR codes, and badges to your custom domain.
  static String get baseUrl {
    if (_customDomain.trim().isNotEmpty) {
      return _customDomain.trim().replaceAll(RegExp(r'/+$'), '');
    }
    if (kIsWeb && kDebugMode) {
      try {
        final origin = Uri.base.origin;
        if (origin.isNotEmpty && !origin.startsWith('null')) {
          return origin;
        }
      } catch (_) {}
    }
    return _defaultHostedUrl;
  }

  /// Display host without protocol (e.g. `connecthub.dev` or `connecthub-hub-2026.web.app`).
  static String get displayHost =>
      baseUrl.replaceFirst(RegExp(r'^https?://'), '').replaceAll(RegExp(r'/+$'), '');

  /// Generates the public portfolio URL for a given username or identifier.
  /// Format: {baseUrl}/#/portfolio/{username}
  static String buildUrl(String username) {
    final cleanBase = baseUrl.replaceAll(RegExp(r'/+$'), '');
    final cleanUsername = Uri.encodeComponent(username.trim());
    return '$cleanBase/#/portfolio/$cleanUsername';
  }
}
