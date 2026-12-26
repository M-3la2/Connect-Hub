import 'package:cloud_firestore/cloud_firestore.dart';

/// Kanban pipeline stages for tracking job applications (inspired by Simplify.jobs / Teal).
enum ApplicationStage {
  saved('saved', 'Saved'),
  applied('applied', 'Applied'),
  interview('interview', 'Interview'),
  offer('offer', 'Offer');

  final String id;
  final String label;

  const ApplicationStage(this.id, this.label);

  ApplicationStage? get nextStage {
    final idx = ApplicationStage.values.indexOf(this);
    if (idx + 1 < ApplicationStage.values.length) {
      return ApplicationStage.values[idx + 1];
    }
    return null;
  }

  static ApplicationStage fromString(String? value) {
    final clean = value?.trim().toLowerCase();
    for (final stage in ApplicationStage.values) {
      if (stage.id == clean) return stage;
    }
    return ApplicationStage.saved;
  }
}

/// Tracked job application stored under `users/{uid}/tracked_applications/{id}`.
class TrackedApplicationModel {
  final String id;
  final String company;
  final String role;
  final String? salaryTarget;
  final ApplicationStage stage;
  final String? notes;
  final DateTime? updatedAt;

  const TrackedApplicationModel({
    required this.id,
    required this.company,
    required this.role,
    this.salaryTarget,
    this.stage = ApplicationStage.saved,
    this.notes,
    this.updatedAt,
  });

  factory TrackedApplicationModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['updatedAt'];
    return TrackedApplicationModel(
      id: id,
      company: (map['company'] as String?) ?? '',
      role: (map['role'] as String?) ?? '',
      salaryTarget: map['salaryTarget'] as String?,
      stage: ApplicationStage.fromString(map['stage'] as String?),
      notes: map['notes'] as String?,
      updatedAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory TrackedApplicationModel.fromDoc(DocumentSnapshot doc) =>
      TrackedApplicationModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'company': company.trim(),
        'role': role.trim(),
        if (salaryTarget != null && salaryTarget!.trim().isNotEmpty)
          'salaryTarget': salaryTarget!.trim(),
        'stage': stage.id,
        if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
