import 'package:cloud_firestore/cloud_firestore.dart';

/// Levels.fyi-style Total Compensation & 4-Year Equity Offer model.
class CompOfferModel {
  final String label;
  final double baseSalary;
  final double annualBonus;
  final double signOnBonus;
  final double fourYearEquityGrant;
  final double equityGrowthMultiplier;

  const CompOfferModel({
    required this.label,
    required this.baseSalary,
    this.annualBonus = 0,
    this.signOnBonus = 0,
    this.fourYearEquityGrant = 0,
    this.equityGrowthMultiplier = 1.0,
  });

  /// Annualized equity value using a standard 4-year vesting schedule.
  double get annualEquity => (fourYearEquityGrant * equityGrowthMultiplier) / 4.0;

  /// Year 1 Total Compensation (includes full sign-on bonus).
  double get yearOneTotalComp => baseSalary + annualBonus + signOnBonus + annualEquity;

  /// Annualized 4-year average Total Compensation.
  double get fourYearAvgTotalComp =>
      baseSalary + annualBonus + (signOnBonus / 4.0) + annualEquity;

  /// Cumulative 4-year total earnings.
  double get fourYearCumulative =>
      (baseSalary * 4) + (annualBonus * 4) + signOnBonus + (fourYearEquityGrant * equityGrowthMultiplier);
}

/// Crowdsourced anonymous salary benchmark entry.
class SalaryBenchmarkEntry {
  final String id;
  final String role;
  final String level;
  final String location;
  final String company;
  final double baseSalary;
  final double annualEquity;
  final double annualBonus;
  final String currency;

  const SalaryBenchmarkEntry({
    required this.id,
    required this.role,
    required this.level,
    required this.location,
    required this.company,
    required this.baseSalary,
    this.annualEquity = 0,
    this.annualBonus = 0,
    this.currency = 'USD',
  });

  double get totalComp => baseSalary + annualEquity + annualBonus;

  factory SalaryBenchmarkEntry.fromMap(Map<String, dynamic> map, String id) {
    return SalaryBenchmarkEntry(
      id: id,
      role: (map['role'] ?? '').toString(),
      level: (map['level'] ?? '').toString(),
      location: (map['location'] ?? '').toString(),
      company: (map['company'] ?? '').toString(),
      baseSalary: (map['baseSalary'] as num?)?.toDouble() ?? 0,
      annualEquity: (map['annualEquity'] as num?)?.toDouble() ?? 0,
      annualBonus: (map['annualBonus'] as num?)?.toDouble() ?? 0,
      currency: (map['currency'] ?? 'USD').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'role': role,
        'level': level,
        'location': location,
        'company': company,
        'baseSalary': baseSalary,
        'annualEquity': annualEquity,
        'annualBonus': annualBonus,
        'currency': currency,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
