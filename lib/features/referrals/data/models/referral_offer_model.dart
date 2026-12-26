import 'package:cloud_firestore/cloud_firestore.dart';

/// Employee referral offer posted by a work-verified insider (inspired by Refer.me).
class ReferralOfferModel {
  final String id;
  final String insiderUid;
  final String insiderName;
  final String companyDomain;
  final String rolesAccepting;
  final String notes;
  final List<String> requesterUids;
  final DateTime? createdAt;

  const ReferralOfferModel({
    required this.id,
    required this.insiderUid,
    required this.insiderName,
    required this.companyDomain,
    required this.rolesAccepting,
    required this.notes,
    this.requesterUids = const [],
    this.createdAt,
  });

  bool hasRequested(String uid) => requesterUids.contains(uid);

  factory ReferralOfferModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    return ReferralOfferModel(
      id: id,
      insiderUid: (map['insiderUid'] as String?) ?? '',
      insiderName: (map['insiderName'] as String?) ?? 'Verified Insider',
      companyDomain: (map['companyDomain'] as String?) ?? 'company.com',
      rolesAccepting: (map['rolesAccepting'] as String?) ?? 'Engineering',
      notes: (map['notes'] as String?) ?? '',
      requesterUids: (map['requesterUids'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      createdAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory ReferralOfferModel.fromDoc(DocumentSnapshot doc) =>
      ReferralOfferModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'insiderUid': insiderUid,
        'insiderName': insiderName,
        'companyDomain': companyDomain,
        'rolesAccepting': rolesAccepting.trim(),
        'notes': notes.trim(),
        'requesterUids': requesterUids,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
