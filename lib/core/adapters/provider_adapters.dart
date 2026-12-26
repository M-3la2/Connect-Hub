import 'package:flutter/foundation.dart';

/// Explicit configuration state for external third-party integrations.
/// Never presents an unconfigured or test-mode provider as production-ready.
enum ProviderMode {
  testMode,
  production,
}

class ProviderAdapterStatus {
  final String id;
  final String name;
  final String category;
  final ProviderMode mode;
  final String envVarHint;
  final String setupInstructions;

  const ProviderAdapterStatus({
    required this.id,
    required this.name,
    required this.category,
    required this.mode,
    required this.envVarHint,
    required this.setupInstructions,
  });

  bool get isProduction => mode == ProviderMode.production;
  String get badgeLabel => isProduction ? 'Live' : 'Test Mode';
}

/// Central registry of external provider adapters for ConnectHub.
class ProviderAdapterRegistry {
  ProviderAdapterRegistry._();

  static const String _stripeKey = String.fromEnvironment('STRIPE_PUBLISHABLE_KEY');
  static const String _livekitUrl = String.fromEnvironment('LIVEKIT_WS_URL');
  static const String _esignProvider = String.fromEnvironment('ESIGN_PROVIDER');
  static const String _dnsApiUrl = String.fromEnvironment('DNS_VERIFICATION_API_URL');
  static const String _taxUrl = String.fromEnvironment('TAX_ONBOARDING_BASE_URL');
  static const String _aiUrl = String.fromEnvironment('AI_API_URL');

  static ProviderAdapterStatus get payments => ProviderAdapterStatus(
        id: 'stripe_connect',
        name: 'Stripe Connect Marketplace',
        category: 'Payments & Milestones',
        mode: _stripeKey.isNotEmpty ? ProviderMode.production : ProviderMode.testMode,
        envVarHint: 'STRIPE_PUBLISHABLE_KEY + STRIPE_SECRET_KEY',
        setupInstructions:
            'Configure Stripe Connect keys and idempotent webhook endpoint on the server to enable real milestone charges and payouts.',
      );

  static ProviderAdapterStatus get liveMedia => ProviderAdapterStatus(
        id: 'livekit_daily',
        name: 'LiveKit / Daily WebRTC',
        category: 'Audio Rooms & Video Webinars',
        mode: _livekitUrl.isNotEmpty ? ProviderMode.production : ProviderMode.testMode,
        envVarHint: 'LIVEKIT_WS_URL + LIVEKIT_API_KEY',
        setupInstructions:
            'Provide a LiveKit or Daily.co token endpoint to upgrade presence-backed test rooms to live WebRTC media streams.',
      );

  static ProviderAdapterStatus get eSign => ProviderAdapterStatus(
        id: 'esign_adapter',
        name: 'Dropbox Sign / DocuSign',
        category: 'SOW & NDA E-Signatures',
        mode: _esignProvider.isNotEmpty ? ProviderMode.production : ProviderMode.testMode,
        envVarHint: 'ESIGN_PROVIDER + ESIGN_API_KEY',
        setupInstructions:
            'Connect Dropbox Sign or DocuSign API credentials and webhook callback for legally binding signature envelopes.',
      );

  static ProviderAdapterStatus get customDomains => ProviderAdapterStatus(
        id: 'dns_ssl',
        name: 'Custom Domain CNAME & SSL',
        category: 'Portfolio Domains',
        mode: _dnsApiUrl.isNotEmpty ? ProviderMode.production : ProviderMode.testMode,
        envVarHint: 'DNS_VERIFICATION_API_URL',
        setupInstructions:
            'Point your CNAME to connecthub-hub-2026.web.app and configure Firebase Hosting / Cloudflare Custom Hostnames API for automated SSL.',
      );

  static ProviderAdapterStatus get taxCompliance => ProviderAdapterStatus(
        id: 'tax_compliance',
        name: 'Hosted Tax Forms (W-8BEN / W-9 / VAT)',
        category: 'Global Compliance',
        mode: _taxUrl.isNotEmpty ? ProviderMode.production : ProviderMode.testMode,
        envVarHint: 'TAX_ONBOARDING_BASE_URL',
        setupInstructions:
            'Connect a provider-hosted tax collection flow (Stripe Connect / Deel). ConnectHub never stores raw SSN/TIN numbers.',
      );

  static ProviderAdapterStatus get aiEngine => ProviderAdapterStatus(
        id: 'connecthub_ai',
        name: 'ConnectHub AI (FastAPI + Gemini)',
        category: 'AI Assistance',
        mode: _aiUrl.isNotEmpty ? ProviderMode.production : ProviderMode.testMode,
        envVarHint: 'AI_API_URL',
        setupInstructions:
            'Run connecthub-ai (uvicorn app.main:app) and pass --dart-define=AI_API_URL=https://your-host. Local grounded fallbacks remain active otherwise.',
      );

  static List<ProviderAdapterStatus> get all => [
        payments,
        liveMedia,
        eSign,
        customDomains,
        taxCompliance,
        aiEngine,
      ];

  static bool get isWebPlatform => kIsWeb;
}
