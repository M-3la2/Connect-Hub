import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../features/splash/presentation/views/splash_view.dart';
import 'pages/connecthub_landing_page.dart';
import 'pages/portfolio_page.dart';

/// Prepares clean, SEO-ready and scalable routing for web portfolio URLs:
/// - /                       (ConnectHub Landing & Handle-Claim Page)
/// - /app                    (Full Authenticated ConnectHub App)
/// - /#/portfolio/{username} (e.g. /#/portfolio/username)
/// - /#/portfolio/{uid}      (e.g. /#/portfolio/a8dJ92kLmNQ...)
/// - /portfolio/{username}
class PortfolioRouter {
  PortfolioRouter._();

  static const String rootRoute = '/';
  static const String appRoute = '/app';
  static const String portfolioPrefix = '/portfolio';

  /// Generates routes for the Web experience.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    String rawName = settings.name ?? '/';

    // On Flutter Web, if root route was provided, inspect browser's actual Uri.base fragment
    if (kIsWeb && (rawName == '/' || rawName.isEmpty)) {
      final base = Uri.base;
      if (base.fragment.isNotEmpty) {
        rawName = base.fragment;
      } else if (base.pathSegments.isNotEmpty) {
        rawName = base.path;
      }
    }

    // Normalize hash fragments (e.g. "#/portfolio/shafay" -> "/portfolio/shafay")
    String effectivePath = rawName;
    if (effectivePath.contains('#')) {
      final parts = effectivePath.split('#');
      effectivePath = parts.length > 1 ? parts[1] : parts[0];
    }
    if (!effectivePath.startsWith('/')) {
      effectivePath = '/$effectivePath';
    }

    final uri = Uri.tryParse(effectivePath);
    if (uri == null || uri.path == '/' || uri.path.isEmpty) {
      return _buildRoute(const ConnectHubLandingPage());
    }

    final pathSegments = uri.pathSegments;

    // Full ConnectHub app route
    if (pathSegments.isNotEmpty && pathSegments[0] == 'app') {
      return _buildRoute(const SplashView());
    }

    // Matches /portfolio/:identifier (username or uid)
    if (pathSegments.isNotEmpty && pathSegments[0] == 'portfolio') {
      final identifier = pathSegments.length > 1 && pathSegments[1].trim().isNotEmpty
          ? pathSegments[1].trim()
          : null;
      if (identifier == null) {
        return _buildRoute(const ConnectHubLandingPage());
      }
      return _buildRoute(WebPortfolioPage(identifier: identifier));
    }

    // Direct slug route e.g. /:username
    if (pathSegments.length == 1 && pathSegments[0].isNotEmpty) {
      return _buildRoute(WebPortfolioPage(identifier: pathSegments[0].trim()));
    }

    return _buildRoute(const ConnectHubLandingPage());
  }

  static PageRoute _buildRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }
}
