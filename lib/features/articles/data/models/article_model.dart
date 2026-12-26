import 'package:cloud_firestore/cloud_firestore.dart';

/// Technical blog article stored under `users/{uid}/articles/{articleId}`
/// (inspired by Hashnode & Substack).
class ArticleModel {
  final String id;
  final String authorUid;
  final String authorName;
  final String title;
  final String summary;
  final String markdownBody;
  final List<String> tags;
  final int readMinutes;
  final DateTime? publishedAt;

  const ArticleModel({
    required this.id,
    required this.authorUid,
    required this.authorName,
    required this.title,
    required this.summary,
    required this.markdownBody,
    this.tags = const [],
    this.readMinutes = 2,
    this.publishedAt,
  });

  static int estimateReadMinutes(String text) {
    final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    return (words / 200).ceil().clamp(1, 60);
  }

  factory ArticleModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final body = (map['markdownBody'] as String?) ?? '';
    final rawDate = map['publishedAt'];
    return ArticleModel(
      id: id,
      authorUid: (map['authorUid'] as String?) ?? '',
      authorName: (map['authorName'] as String?) ?? 'Author',
      title: (map['title'] as String?) ?? 'Untitled Article',
      summary: (map['summary'] as String?) ?? '',
      markdownBody: body,
      tags: (map['tags'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      readMinutes: (map['readMinutes'] as num?)?.toInt() ?? estimateReadMinutes(body),
      publishedAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory ArticleModel.fromDoc(DocumentSnapshot doc) =>
      ArticleModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'authorUid': authorUid,
        'authorName': authorName,
        'title': title.trim(),
        'summary': summary.trim(),
        'markdownBody': markdownBody.trim(),
        'tags': tags,
        'readMinutes': estimateReadMinutes(markdownBody),
        'publishedAt': FieldValue.serverTimestamp(),
      };
}
