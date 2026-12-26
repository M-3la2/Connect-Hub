/// Interactive Freelance Project Scope & Budget Estimator model.
class ScopeAddon {
  final String id;
  final String label;
  final double priceUsd;
  final int extraDays;

  const ScopeAddon({
    required this.id,
    required this.label,
    required this.priceUsd,
    required this.extraDays,
  });
}

class ScopeEstimateResult {
  final double minPriceUsd;
  final double maxPriceUsd;
  final int minWeeks;
  final int maxWeeks;

  const ScopeEstimateResult({
    required this.minPriceUsd,
    required this.maxPriceUsd,
    required this.minWeeks,
    required this.maxWeeks,
  });
}

class ScopeEstimatorEngine {
  static const Map<String, double> basePrices = {
    'Landing Page': 1200,
    'Mobile App (Flutter)': 4500,
    'SaaS Web MVP': 6000,
    'AI Agent / Integration': 3500,
  };

  static const Map<String, int> baseDays = {
    'Landing Page': 7,
    'Mobile App (Flutter)': 28,
    'SaaS Web MVP': 35,
    'AI Agent / Integration': 18,
  };

  static const Map<String, double> complexityMultipliers = {
    'Standard': 1.0,
    'Advanced': 1.35,
    'Enterprise': 1.75,
  };

  static const List<ScopeAddon> defaultAddons = [
    ScopeAddon(id: 'auth', label: 'Auth & Role Permissions', priceUsd: 600, extraDays: 4),
    ScopeAddon(id: 'payments', label: 'Stripe / Billing Integration', priceUsd: 900, extraDays: 5),
    ScopeAddon(id: 'ai', label: 'AI Assistant / RAG Feature', priceUsd: 1400, extraDays: 7),
    ScopeAddon(id: 'seo', label: 'SEO, Analytics & CI/CD', priceUsd: 450, extraDays: 3),
  ];

  static ScopeEstimateResult calculate({
    required String projectType,
    required String complexity,
    required List<ScopeAddon> selectedAddons,
    required bool rushDelivery,
  }) {
    final base = basePrices[projectType] ?? 2500;
    final days = baseDays[projectType] ?? 14;
    final mult = complexityMultipliers[complexity] ?? 1.0;

    final addonsPrice = selectedAddons.fold<double>(0, (sum, a) => sum + a.priceUsd);
    final addonsDays = selectedAddons.fold<int>(0, (sum, a) => sum + a.extraDays);

    var subtotal = (base * mult) + addonsPrice;
    var totalDays = ((days * mult) + addonsDays).round();

    if (rushDelivery) {
      subtotal *= 1.25;
      totalDays = (totalDays * 0.7).ceil().clamp(3, 365);
    }

    final minPrice = (subtotal * 0.9).roundToDouble();
    final maxPrice = (subtotal * 1.15).roundToDouble();
    final minWeeks = (totalDays / 7.0).floor().clamp(1, 52);
    final maxWeeks = ((totalDays / 7.0).ceil() + 1).clamp(minWeeks, 60);

    return ScopeEstimateResult(
      minPriceUsd: minPrice,
      maxPriceUsd: maxPrice,
      minWeeks: minWeeks,
      maxWeeks: maxWeeks,
    );
  }
}
