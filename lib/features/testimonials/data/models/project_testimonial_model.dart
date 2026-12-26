import 'package:cloud_firestore/cloud_firestore.dart';

/// Contra-style Verified Client Testimonial tied directly to a shipped project.
class ProjectTestimonialModel {
  final String id;
  final String clientName;
  final String clientRole;
  final String clientCompany;
  final String projectTitle;
  final String quote;
  final String outcomeBadge;
  final int rating;
  final bool verified;
  final String? authorUid;
  final DateTime? createdAt;

  const ProjectTestimonialModel({
    required this.id,
    required this.clientName,
    required this.clientRole,
    required this.clientCompany,
    required this.projectTitle,
    required this.quote,
    this.outcomeBadge = 'Delivered On Time',
    this.rating = 5,
    this.verified = true,
    this.authorUid,
    this.createdAt,
  });

  factory ProjectTestimonialModel.fromMap(Map<String, dynamic> map, String id) {
    final ts = map['createdAt'];
    return ProjectTestimonialModel(
      id: id,
      clientName: (map['clientName'] ?? '').toString(),
      clientRole: (map['clientRole'] ?? '').toString(),
      clientCompany: (map['clientCompany'] ?? '').toString(),
      projectTitle: (map['projectTitle'] ?? '').toString(),
      quote: (map['quote'] ?? '').toString(),
      outcomeBadge: (map['outcomeBadge'] ?? 'Delivered On Time').toString(),
      rating: (map['rating'] as num?)?.toInt() ?? 5,
      verified: map['verified'] == true,
      authorUid: map['authorUid']?.toString(),
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'clientName': clientName,
        'clientRole': clientRole,
        'clientCompany': clientCompany,
        'projectTitle': projectTitle,
        'quote': quote,
        'outcomeBadge': outcomeBadge,
        'rating': rating.clamp(1, 5),
        'verified': verified,
        if (authorUid != null) 'authorUid': authorUid,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
