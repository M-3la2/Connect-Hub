import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Explicit consent record for recording, AI processing, reference checks,
/// and selective data sharing.
class ConsentRecord {
  final String id;
  final String userId;
  final String scope; // audio_recording | ai_onboarding | reference_check | multi_apply | analytics_ab
  final bool granted;
  final String summary;
  final DateTime recordedAt;

  const ConsentRecord({
    required this.id,
    required this.userId,
    required this.scope,
    required this.granted,
    required this.summary,
    required this.recordedAt,
  });

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'scope': scope,
        'granted': granted,
        'summary': summary,
        'recordedAt': Timestamp.fromDate(recordedAt),
      };

  factory ConsentRecord.fromMap(Map<String, dynamic> map, String id) {
    final ts = map['recordedAt'];
    return ConsentRecord(
      id: id,
      userId: (map['userId'] ?? '').toString(),
      scope: (map['scope'] ?? '').toString(),
      granted: map['granted'] == true,
      summary: (map['summary'] ?? '').toString(),
      recordedAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}

/// Centralized consent recording, audit trail logging, and user data export.
class ConsentAndAuditService {
  static Future<void> recordConsent({
    required String userId,
    required String scope,
    required bool granted,
    required String summary,
  }) async {
    final record = ConsentRecord(
      id: '',
      userId: userId,
      scope: scope,
      granted: granted,
      summary: summary,
      recordedAt: DateTime.now(),
    );
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('consent_records')
        .add(record.toMap());
  }

  static Future<void> logAuditEvent({
    required String actorUid,
    required String action,
    required String targetType,
    required String targetId,
    Map<String, dynamic> metadata = const {},
  }) async {
    await FirebaseFirestore.instance.collection('audit_logs').add({
      'actorUid': actorUid,
      'action': action,
      'targetType': targetType,
      'targetId': targetId,
      'metadata': metadata,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Generates a portable JSON snapshot of user-controlled profile & preferences.
  static String buildPortableExportJson({
    required String uid,
    required String name,
    required String email,
    required Map<String, dynamic> profileData,
  }) {
    final payload = {
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'platform': 'ConnectHub',
      'userId': uid,
      'name': name,
      'email': email,
      'profile': profileData,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
