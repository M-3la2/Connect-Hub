import 'package:cloud_firestore/cloud_firestore.dart';

/// Validates corporate work emails for the Verified Workplace Badge
/// (inspired by Peerlist & Maimai).
class WorkEmailVerifier {
  static const Set<String> _freeConsumerDomains = {
    'gmail.com',
    'googlemail.com',
    'yahoo.com',
    'hotmail.com',
    'outlook.com',
    'live.com',
    'icloud.com',
    'me.com',
    'aol.com',
    'proton.me',
    'protonmail.com',
    'yandex.com',
    'mail.com',
  };

  /// Returns the normalized corporate domain (e.g. `stripe.com`) if valid,
  /// or throws an [ArgumentError] with a user-friendly reason.
  static String extractCorporateDomain(String email) {
    final clean = email.trim().toLowerCase();
    final parts = clean.split('@');
    if (parts.length != 2 || parts[0].isEmpty || !parts[1].contains('.')) {
      throw ArgumentError('Please enter a valid work email address.');
    }
    final domain = parts[1];
    if (_freeConsumerDomains.contains(domain)) {
      throw ArgumentError(
        'Please use your company or university email (personal @$domain emails cannot be work-verified).',
      );
    }
    return domain;
  }
}

/// Peer endorsement tied to a specific skill or project under
/// `users/{userId}/endorsements/{endorsementId}`.
class EndorsementModel {
  final String id;
  final String authorUid;
  final String authorName;
  final String? authorHeadline;
  final String relationship; // e.g. 'Teammate', 'Manager', 'Client', 'Collaborator'
  final String? projectOrSkill;
  final String comment;
  final DateTime? createdAt;

  const EndorsementModel({
    required this.id,
    required this.authorUid,
    required this.authorName,
    this.authorHeadline,
    required this.relationship,
    this.projectOrSkill,
    required this.comment,
    this.createdAt,
  });

  factory EndorsementModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    DateTime? parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate);
    }

    return EndorsementModel(
      id: id,
      authorUid: (map['authorUid'] as String?) ?? '',
      authorName: (map['authorName'] as String?) ?? 'Peer',
      authorHeadline: map['authorHeadline'] as String?,
      relationship: (map['relationship'] as String?) ?? 'Collaborator',
      projectOrSkill: map['projectOrSkill'] as String?,
      comment: (map['comment'] as String?) ?? '',
      createdAt: parsedDate,
    );
  }

  factory EndorsementModel.fromDoc(DocumentSnapshot doc) {
    return EndorsementModel.fromMap(
      doc.data() as Map<String, dynamic>? ?? {},
      id: doc.id,
    );
  }

  Map<String, dynamic> toMap() => {
        'authorUid': authorUid,
        'authorName': authorName,
        if (authorHeadline != null && authorHeadline!.trim().isNotEmpty)
          'authorHeadline': authorHeadline!.trim(),
        'relationship': relationship,
        if (projectOrSkill != null && projectOrSkill!.trim().isNotEmpty)
          'projectOrSkill': projectOrSkill!.trim(),
        'comment': comment.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      };
}
