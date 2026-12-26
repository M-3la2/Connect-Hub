import 'package:cloud_firestore/cloud_firestore.dart';

/// Module 5: Full-Lifecycle Recruiter ATS Candidate Card with Scorecard & Integrity Flags.
/// Integrity flags are strictly human-reviewable with appeal support — never auto-reject.
class AtsCandidateRecord {
  final String id;
  final String candidateName;
  final String roleTitle;
  final String stage; // Applied | Screening | Take-Home | Interview | Offer
  final int scorecardAverage; // 1–5
  final String privateNotes;
  final bool hasIntegrityFlag;
  final String? integrityEvidence;
  final bool candidateAppealed;

  const AtsCandidateRecord({
    required this.id,
    required this.candidateName,
    required this.roleTitle,
    this.stage = 'Applied',
    this.scorecardAverage = 4,
    this.privateNotes = '',
    this.hasIntegrityFlag = false,
    this.integrityEvidence,
    this.candidateAppealed = false,
  });

  static const List<String> stages = ['Applied', 'Screening', 'Take-Home', 'Interview', 'Offer'];

  String get nextStage {
    final idx = stages.indexOf(stage);
    if (idx < 0 || idx >= stages.length - 1) return stages.last;
    return stages[idx + 1];
  }

  /// Safety guarantee: Integrity flags only request human review and NEVER auto-reject.
  bool get allowsAutoReject => false;

  Map<String, dynamic> toMap() => {
        'candidateName': candidateName,
        'roleTitle': roleTitle,
        'stage': stage,
        'scorecardAverage': scorecardAverage.clamp(1, 5),
        'privateNotes': privateNotes,
        'hasIntegrityFlag': hasIntegrityFlag,
        if (integrityEvidence != null) 'integrityEvidence': integrityEvidence,
        'candidateAppealed': candidateAppealed,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory AtsCandidateRecord.fromMap(Map<String, dynamic> map, String id) {
    return AtsCandidateRecord(
      id: id,
      candidateName: (map['candidateName'] ?? '').toString(),
      roleTitle: (map['roleTitle'] ?? '').toString(),
      stage: (map['stage'] ?? 'Applied').toString(),
      scorecardAverage: (map['scorecardAverage'] as num?)?.toInt() ?? 4,
      privateNotes: (map['privateNotes'] ?? '').toString(),
      hasIntegrityFlag: map['hasIntegrityFlag'] == true,
      integrityEvidence: map['integrityEvidence']?.toString(),
      candidateAppealed: map['candidateAppealed'] == true,
    );
  }
}

/// Candidate-consented Structured Manager Reference Check.
class StructuredReferenceModel {
  final String id;
  final String managerName;
  final String relationship;
  final String summary;
  final bool candidateConsented;
  final DateTime recordedAt;

  const StructuredReferenceModel({
    required this.id,
    required this.managerName,
    required this.relationship,
    required this.summary,
    required this.candidateConsented,
    required this.recordedAt,
  });

  Map<String, dynamic> toMap() => {
        'managerName': managerName,
        'relationship': relationship,
        'summary': summary,
        'candidateConsented': candidateConsented,
        'recordedAt': Timestamp.fromDate(recordedAt),
      };
}
