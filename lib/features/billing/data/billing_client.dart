import 'dart:convert';
import 'package:http/http.dart' as http;

enum BillingRegion { globalUsd, egyptEgp }

enum BillingPlan { monthly, oneTime }

class CheckoutSessionResult {
  final bool ok;
  final String? checkoutUrl;
  final String message;

  const CheckoutSessionResult({
    required this.ok,
    this.checkoutUrl,
    required this.message,
  });
}

/// Client for ConnectHub's real Stripe (USD) and Paymob/Fawry (Egypt EGP) endpoints.
class BillingClient {
  static const String _defaultApiUrl =
      String.fromEnvironment('AI_API_URL', defaultValue: 'http://127.0.0.1:8000');

  static String get apiBaseUrl => _defaultApiUrl.replaceAll(RegExp(r'/+$'), '');

  static String priceLabel(BillingRegion region, BillingPlan plan) {
    if (region == BillingRegion.egyptEgp) {
      return plan == BillingPlan.monthly ? '199 EGP / mo' : '499 EGP one-time';
    }
    return plan == BillingPlan.monthly ? '\$7 / mo' : '\$19 one-time';
  }

  static Future<CheckoutSessionResult> createCheckoutSession({
    required BillingRegion region,
    required BillingPlan plan,
    required String uid,
    required String email,
    required String fullName,
    String phone = '+201000000000',
  }) async {
    final planKey = plan == BillingPlan.monthly ? 'monthly' : 'one_time';
    final isEgypt = region == BillingRegion.egyptEgp;
    final endpoint = isEgypt
        ? '$apiBaseUrl/billing/checkout/paymob'
        : '$apiBaseUrl/billing/checkout/stripe';

    final body = isEgypt
        ? {
            'uid': uid,
            'email': email,
            'full_name': fullName,
            'phone': phone,
            'plan': planKey,
          }
        : {
            'uid': uid,
            'email': email,
            'plan': planKey,
          };

    try {
      final resp = await http
          .post(
            Uri.parse(endpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(resp.body);
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        final data = decoded['data'] as Map<String, dynamic>? ?? {};
        final url = (data['checkout_url'] ?? '').toString();
        if (url.isNotEmpty) {
          return CheckoutSessionResult(
            ok: true,
            checkoutUrl: url,
            message: 'Redirecting to secure checkout...',
          );
        }
      }
      final detail = decoded is Map
          ? (decoded['detail'] ?? decoded['message'] ?? 'Checkout unavailable').toString()
          : 'Checkout unavailable';
      return CheckoutSessionResult(ok: false, message: detail);
    } catch (_) {
      return CheckoutSessionResult(
        ok: false,
        message:
            'Could not reach billing backend ($apiBaseUrl). Deploy connecthub-ai with Stripe / Paymob keys and pass --dart-define=AI_API_URL=https://your-ai-host.',
      );
    }
  }
}
