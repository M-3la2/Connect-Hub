import 'package:cloud_firestore/cloud_firestore.dart';

/// Anonymous post in the Verified Company Lounge (inspired by TeamBlind).
/// Displays ONLY the verified corporate domain (e.g. `@company.com`), never the author's name.
class CompanyLoungePostModel {
  final String id;
  final String authorUid;
  final String verifiedDomain;
  final String topic; // 'Interview Loop' | 'Culture' | 'Compensation' | 'AMA'
  final String title;
  final String body;
  final int helpfulCount;
  final DateTime? createdAt;

  const CompanyLoungePostModel({
    required this.id,
    required this.authorUid,
    required this.verifiedDomain,
    required this.topic,
    required this.title,
    required this.body,
    this.helpfulCount = 0,
    this.createdAt,
  });

  factory CompanyLoungePostModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    return CompanyLoungePostModel(
      id: id,
      authorUid: (map['authorUid'] as String?) ?? '',
      verifiedDomain: (map['verifiedDomain'] as String?) ?? 'verified',
      topic: (map['topic'] as String?) ?? 'Interview Loop',
      title: (map['title'] as String?) ?? '',
      body: (map['body'] as String?) ?? '',
      helpfulCount: (map['helpfulCount'] as num?)?.toInt() ?? 0,
      createdAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory CompanyLoungePostModel.fromDoc(DocumentSnapshot doc) =>
      CompanyLoungePostModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'authorUid': authorUid,
        'verifiedDomain': verifiedDomain,
        'topic': topic,
        'title': title.trim(),
        'body': body.trim(),
        'helpfulCount': helpfulCount,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
