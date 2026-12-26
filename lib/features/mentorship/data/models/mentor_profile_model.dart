import 'package:cloud_firestore/cloud_firestore.dart';

/// ADPList-style 1:1 Mentor profile with impact minutes, topics, and reviews.
class MentorProfileModel {
  final String uid;
  final String name;
  final String roleTitle;
  final String company;
  final List<String> topics;
  final int sessionMinutes;
  final int totalImpactMinutes;
  final int completedSessions;
  final double averageRating;
  final int reviewCount;
  final String bio;
  final String? availabilityNote;

  const MentorProfileModel({
    required this.uid,
    required this.name,
    required this.roleTitle,
    required this.company,
    required this.topics,
    this.sessionMinutes = 30,
    this.totalImpactMinutes = 0,
    this.completedSessions = 0,
    this.averageRating = 5.0,
    this.reviewCount = 0,
    this.bio = '',
    this.availabilityNote,
  });

  factory MentorProfileModel.fromMap(Map<String, dynamic> map, String uid) {
    return MentorProfileModel(
      uid: uid,
      name: (map['name'] ?? '').toString(),
      roleTitle: (map['roleTitle'] ?? '').toString(),
      company: (map['company'] ?? '').toString(),
      topics: List<String>.from(map['topics'] ?? const []),
      sessionMinutes: (map['sessionMinutes'] as num?)?.toInt() ?? 30,
      totalImpactMinutes: (map['totalImpactMinutes'] as num?)?.toInt() ?? 0,
      completedSessions: (map['completedSessions'] as num?)?.toInt() ?? 0,
      averageRating: (map['averageRating'] as num?)?.toDouble() ?? 5.0,
      reviewCount: (map['reviewCount'] as num?)?.toInt() ?? 0,
      bio: (map['bio'] ?? '').toString(),
      availabilityNote: map['availabilityNote']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'roleTitle': roleTitle,
        'company': company,
        'topics': topics,
        'sessionMinutes': sessionMinutes,
        'totalImpactMinutes': totalImpactMinutes,
        'completedSessions': completedSessions,
        'averageRating': averageRating,
        'reviewCount': reviewCount,
        'bio': bio,
        if (availabilityNote != null) 'availabilityNote': availabilityNote,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  /// Computes updated average rating after adding a new 1–5 star review.
  double nextAverageRating(int newStars) {
    final clamped = newStars.clamp(1, 5);
    if (reviewCount <= 0) return clamped.toDouble();
    final total = (averageRating * reviewCount) + clamped;
    return double.parse((total / (reviewCount + 1)).toStringAsFixed(2));
  }
}

class MentorSessionBooking {
  final String id;
  final String mentorUid;
  final String menteeUid;
  final String menteeName;
  final String topic;
  final String preferredSlot;
  final int durationMinutes;
  final String status; // requested | completed
  final int? rating;
  final String? reviewText;
  final DateTime? createdAt;

  const MentorSessionBooking({
    required this.id,
    required this.mentorUid,
    required this.menteeUid,
    required this.menteeName,
    required this.topic,
    required this.preferredSlot,
    this.durationMinutes = 30,
    this.status = 'requested',
    this.rating,
    this.reviewText,
    this.createdAt,
  });

  factory MentorSessionBooking.fromMap(Map<String, dynamic> map, String id) {
    final ts = map['createdAt'];
    return MentorSessionBooking(
      id: id,
      mentorUid: (map['mentorUid'] ?? '').toString(),
      menteeUid: (map['menteeUid'] ?? '').toString(),
      menteeName: (map['menteeName'] ?? '').toString(),
      topic: (map['topic'] ?? '').toString(),
      preferredSlot: (map['preferredSlot'] ?? '').toString(),
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 30,
      status: (map['status'] ?? 'requested').toString(),
      rating: (map['rating'] as num?)?.toInt(),
      reviewText: map['reviewText']?.toString(),
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'mentorUid': mentorUid,
        'menteeUid': menteeUid,
        'menteeName': menteeName,
        'topic': topic,
        'preferredSlot': preferredSlot,
        'durationMinutes': durationMinutes,
        'status': status,
        if (rating != null) 'rating': rating,
        if (reviewText != null) 'reviewText': reviewText,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
