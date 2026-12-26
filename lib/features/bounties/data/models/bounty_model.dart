import 'package:cloud_firestore/cloud_firestore.dart';

/// Paid Open-Source Micro-Bounty (inspired by Algora.io).
class BountyModel {
  final String id;
  final String creatorUid;
  final String orgName;
  final String title;
  final String description;
  final int rewardUsd;
  final String? issueUrl;
  final List<String> tags;
  final String status; // 'open' | 'claimed' | 'completed'
  final List<String> claimantUids;
  final DateTime? createdAt;

  const BountyModel({
    required this.id,
    required this.creatorUid,
    required this.orgName,
    required this.title,
    required this.description,
    required this.rewardUsd,
    this.issueUrl,
    this.tags = const [],
    this.status = 'open',
    this.claimantUids = const [],
    this.createdAt,
  });

  bool hasClaimed(String uid) => claimantUids.contains(uid);

  factory BountyModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    return BountyModel(
      id: id,
      creatorUid: (map['creatorUid'] as String?) ?? '',
      orgName: (map['orgName'] as String?) ?? 'Open Source',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      rewardUsd: (map['rewardUsd'] as num?)?.toInt() ?? 100,
      issueUrl: map['issueUrl'] as String?,
      tags: (map['tags'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      status: (map['status'] as String?) ?? 'open',
      claimantUids: (map['claimantUids'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      createdAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory BountyModel.fromDoc(DocumentSnapshot doc) =>
      BountyModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'creatorUid': creatorUid,
        'orgName': orgName.trim(),
        'title': title.trim(),
        'description': description.trim(),
        'rewardUsd': rewardUsd,
        if (issueUrl != null && issueUrl!.trim().isNotEmpty) 'issueUrl': issueUrl!.trim(),
        'tags': tags,
        'status': status,
        'claimantUids': claimantUids,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
