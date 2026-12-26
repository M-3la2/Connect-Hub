import 'package:cloud_firestore/cloud_firestore.dart';

/// Module 4: Client-funded Milestone Payment (Stripe Connect Adapter).
/// Explicitly does NOT claim regulated legal escrow unless supported by provider & jurisdiction.
class MilestonePaymentModel {
  final String id;
  final String contractTitle;
  final String milestoneName;
  final double amountUsd;
  final String currency;
  final String status; // draft | funded_test | release_requested | released | disputed

  const MilestonePaymentModel({
    required this.id,
    required this.contractTitle,
    required this.milestoneName,
    required this.amountUsd,
    this.currency = 'USD',
    this.status = 'draft',
  });

  static const List<String> validTransitions = [
    'draft',
    'funded_test',
    'release_requested',
    'released',
  ];

  String get nextStatus {
    final idx = validTransitions.indexOf(status);
    if (idx < 0 || idx >= validTransitions.length - 1) return status;
    return validTransitions[idx + 1];
  }

  Map<String, dynamic> toMap() => {
        'contractTitle': contractTitle,
        'milestoneName': milestoneName,
        'amountUsd': amountUsd,
        'currency': currency,
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory MilestonePaymentModel.fromMap(Map<String, dynamic> map, String id) {
    return MilestonePaymentModel(
      id: id,
      contractTitle: (map['contractTitle'] ?? '').toString(),
      milestoneName: (map['milestoneName'] ?? '').toString(),
      amountUsd: (map['amountUsd'] as num?)?.toDouble() ?? 0,
      currency: (map['currency'] ?? 'USD').toString(),
      status: (map['status'] ?? 'draft').toString(),
    );
  }
}

/// Billable Timesheet Entry linked to client approval and invoicing.
class TimesheetEntryModel {
  final String id;
  final String projectTitle;
  final double hours;
  final double hourlyRateUsd;
  final String note;
  final bool clientApproved;

  const TimesheetEntryModel({
    required this.id,
    required this.projectTitle,
    required this.hours,
    required this.hourlyRateUsd,
    this.note = '',
    this.clientApproved = false,
  });

  double get billableTotal => double.parse((hours * hourlyRateUsd).toStringAsFixed(2));

  Map<String, dynamic> toMap() => {
        'projectTitle': projectTitle,
        'hours': hours,
        'hourlyRateUsd': hourlyRateUsd,
        'note': note,
        'clientApproved': clientApproved,
        'createdAt': FieldValue.serverTimestamp(),
      };

  factory TimesheetEntryModel.fromMap(Map<String, dynamic> map, String id) {
    return TimesheetEntryModel(
      id: id,
      projectTitle: (map['projectTitle'] ?? '').toString(),
      hours: (map['hours'] as num?)?.toDouble() ?? 0,
      hourlyRateUsd: (map['hourlyRateUsd'] as num?)?.toDouble() ?? 0,
      note: (map['note'] ?? '').toString(),
      clientApproved: map['clientApproved'] == true,
    );
  }
}

/// Hosted Tax Compliance Status (never stores raw TIN/SSN on ConnectHub).
class TaxComplianceStatusModel {
  final String formType; // W-8BEN | W-9 | VAT
  final String status; // not_started | hosted_onboarding_pending | verified_by_provider
  final double ytdEarningsUsd;

  const TaxComplianceStatusModel({
    required this.formType,
    required this.status,
    required this.ytdEarningsUsd,
  });
}
