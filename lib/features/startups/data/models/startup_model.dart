import 'package:cloud_firestore/cloud_firestore.dart';

/// Member-founded startup showcase listing (inspired by YC Startup Directory).
class StartupModel {
  final String id;
  final String founderUid;
  final String founderName;
  final String name;
  final String oneLiner;
  final String industry; // 'AI' | 'Fintech' | 'DevTools' | 'SaaS' | 'Consumer'
  final String stage; // 'Bootstrapped' | 'Pre-Seed' | 'Seed' | 'Series A+'
  final String? websiteUrl;
  final bool isHiring;
  final DateTime? createdAt;

  const StartupModel({
    required this.id,
    required this.founderUid,
    required this.founderName,
    required this.name,
    required this.oneLiner,
    required this.industry,
    required this.stage,
    this.websiteUrl,
    this.isHiring = false,
    this.createdAt,
  });

  factory StartupModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    return StartupModel(
      id: id,
      founderUid: (map['founderUid'] as String?) ?? '',
      founderName: (map['founderName'] as String?) ?? 'Founder',
      name: (map['name'] as String?) ?? '',
      oneLiner: (map['oneLiner'] as String?) ?? '',
      industry: (map['industry'] as String?) ?? 'AI',
      stage: (map['stage'] as String?) ?? 'Pre-Seed',
      websiteUrl: map['websiteUrl'] as String?,
      isHiring: (map['isHiring'] as bool?) ?? false,
      createdAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory StartupModel.fromDoc(DocumentSnapshot doc) =>
      StartupModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'founderUid': founderUid,
        'founderName': founderName,
        'name': name.trim(),
        'oneLiner': oneLiner.trim(),
        'industry': industry,
        'stage': stage,
        if (websiteUrl != null && websiteUrl!.trim().isNotEmpty) 'websiteUrl': websiteUrl!.trim(),
        'isHiring': isHiring,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
