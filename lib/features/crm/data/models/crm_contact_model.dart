import 'package:cloud_firestore/cloud_firestore.dart';

/// Clay / Dex-style Personal Career CRM contact with keep-in-touch cadence.
class CrmContactModel {
  final String id;
  final String name;
  final String role;
  final String company;
  final String tag; // Recruiter | Mentor | Founder | Hiring Manager | Peer
  final int cadenceDays;
  final String notes;
  final DateTime lastContactedAt;

  const CrmContactModel({
    required this.id,
    required this.name,
    required this.role,
    required this.company,
    this.tag = 'Recruiter',
    this.cadenceDays = 30,
    this.notes = '',
    required this.lastContactedAt,
  });

  DateTime get nextFollowUpDate => lastContactedAt.add(Duration(days: cadenceDays));

  bool isDueAt(DateTime now) => !nextFollowUpDate.isAfter(now);

  int daysUntilDue(DateTime now) => nextFollowUpDate.difference(now).inDays;

  factory CrmContactModel.fromMap(Map<String, dynamic> map, String id) {
    final ts = map['lastContactedAt'];
    return CrmContactModel(
      id: id,
      name: (map['name'] ?? '').toString(),
      role: (map['role'] ?? '').toString(),
      company: (map['company'] ?? '').toString(),
      tag: (map['tag'] ?? 'Recruiter').toString(),
      cadenceDays: (map['cadenceDays'] as num?)?.toInt() ?? 30,
      notes: (map['notes'] ?? '').toString(),
      lastContactedAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'role': role,
        'company': company,
        'tag': tag,
        'cadenceDays': cadenceDays,
        'notes': notes,
        'lastContactedAt': Timestamp.fromDate(lastContactedAt),
      };
}
