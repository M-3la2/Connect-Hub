import 'package:cloud_firestore/cloud_firestore.dart';

/// Build-in-Public traction milestone (inspired by Indie Hackers).
class BuilderMilestoneModel {
  final String id;
  final String authorUid;
  final String authorName;
  final String category; // 'MVP Shipped' | 'First User' | 'Revenue' | 'Open Source'
  final String title;
  final String metricHighlight; // e.g. '$1,000 MRR' or '500 Active Users'
  final String story;
  final int cheerCount;
  final DateTime? createdAt;

  const BuilderMilestoneModel({
    required this.id,
    required this.authorUid,
    required this.authorName,
    required this.category,
    required this.title,
    required this.metricHighlight,
    required this.story,
    this.cheerCount = 0,
    this.createdAt,
  });

  factory BuilderMilestoneModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    return BuilderMilestoneModel(
      id: id,
      authorUid: (map['authorUid'] as String?) ?? '',
      authorName: (map['authorName'] as String?) ?? 'Builder',
      category: (map['category'] as String?) ?? 'MVP Shipped',
      title: (map['title'] as String?) ?? '',
      metricHighlight: (map['metricHighlight'] as String?) ?? '',
      story: (map['story'] as String?) ?? '',
      cheerCount: (map['cheerCount'] as num?)?.toInt() ?? 0,
      createdAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory BuilderMilestoneModel.fromDoc(DocumentSnapshot doc) =>
      BuilderMilestoneModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'authorUid': authorUid,
        'authorName': authorName,
        'category': category,
        'title': title.trim(),
        'metricHighlight': metricHighlight.trim(),
        'story': story.trim(),
        'cheerCount': cheerCount,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
