import 'package:cloud_firestore/cloud_firestore.dart';

/// Topmate-style Priority DM / Async Review request (CV, Portfolio, Code, or Strategy).
class PriorityDmModel {
  final String id;
  final String senderUid;
  final String senderName;
  final String category; // Resume Review | Portfolio Audit | Code Review | Career Q&A
  final String question;
  final String? attachmentUrl;
  final double offerUsd;
  final String status; // pending | answered
  final String? replyText;
  final String? replyVideoUrl;
  final DateTime? createdAt;

  const PriorityDmModel({
    required this.id,
    required this.senderUid,
    required this.senderName,
    required this.category,
    required this.question,
    this.attachmentUrl,
    this.offerUsd = 0,
    this.status = 'pending',
    this.replyText,
    this.replyVideoUrl,
    this.createdAt,
  });

  bool get isAnswered => status == 'answered';

  factory PriorityDmModel.fromMap(Map<String, dynamic> map, String id) {
    final ts = map['createdAt'];
    return PriorityDmModel(
      id: id,
      senderUid: (map['senderUid'] ?? '').toString(),
      senderName: (map['senderName'] ?? '').toString(),
      category: (map['category'] ?? 'Career Q&A').toString(),
      question: (map['question'] ?? '').toString(),
      attachmentUrl: map['attachmentUrl']?.toString(),
      offerUsd: (map['offerUsd'] as num?)?.toDouble() ?? 0,
      status: (map['status'] ?? 'pending').toString(),
      replyText: map['replyText']?.toString(),
      replyVideoUrl: map['replyVideoUrl']?.toString(),
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'senderUid': senderUid,
        'senderName': senderName,
        'category': category,
        'question': question,
        if (attachmentUrl != null && attachmentUrl!.isNotEmpty) 'attachmentUrl': attachmentUrl,
        'offerUsd': offerUsd,
        'status': status,
        if (replyText != null) 'replyText': replyText,
        if (replyVideoUrl != null) 'replyVideoUrl': replyVideoUrl,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
