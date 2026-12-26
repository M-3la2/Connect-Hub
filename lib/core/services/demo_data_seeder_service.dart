import 'package:cloud_firestore/cloud_firestore.dart';

/// Idempotent fictional demo-data seeder so first-time demos show rich,
/// realistic (strictly fictional) companies, mentors, rooms, MRR projects, and Q&A.
class DemoDataSeederService {
  static const List<String> seededCollections = [
    'company_pages',
    'mentors',
    'audio_rooms',
    'mrr_projects',
    'tech_qa',
  ];

  /// Returns the deterministic demo dataset payloads (pure helper for testing).
  static Map<String, Map<String, dynamic>> buildFictionalPayloads({
    required String ownerUid,
    required String ownerName,
  }) {
    return {
      'company_pages/demo_novacloud': {
        'adminUid': ownerUid,
        'name': 'NovaCloud Labs (Demo)',
        'headcountBand': '11–50',
        'mission': 'Building developer-first edge infrastructure for AI-native apps.',
        'techStack': ['Flutter', 'TypeScript', 'Rust', 'Postgres'],
        'followerUids': [ownerUid],
        'coffeeVisitsOpen': true,
        'openRolesCount': 4,
        'isFictionalDemo': true,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'audio_rooms/demo_ama_01': {
        'hostUid': ownerUid,
        'hostName': ownerName,
        'title': 'Scaling AI Portfolios & Remote Careers (Demo AMA)',
        'topic': 'Career & Architecture',
        'mode': 'audio_ama',
        'recordingEnabled': false,
        'isLive': true,
        'participantUids': [ownerUid],
        'isFictionalDemo': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      'mrr_projects/demo_shippulse': {
        'founderUid': ownerUid,
        'founderName': ownerName,
        'projectName': 'ShipPulse Analytics (Demo)',
        'tagline': 'Privacy-first conversion analytics for indie builders',
        'mrrUsd': 4200,
        'momGrowthPercent': 19,
        'activeUsers': 840,
        'openToAcquisition': true,
        'askingPriceUsd': 180000,
        'isFictionalDemo': true,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      'tech_qa/demo_qa_01': {
        'authorUid': ownerUid,
        'authorName': ownerName,
        'title': 'Best practices for offline-first Firestore + Flutter Web caching? (Demo)',
        'body': 'How do you balance instant startup with fresh public portfolio snapshots?',
        'tags': ['flutter', 'firestore', 'architecture'],
        'votes': 14,
        'hasAcceptedAnswer': true,
        'smeVerified': true,
        'isFictionalDemo': true,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      },
      'mentors/$ownerUid': {
        'name': ownerName,
        'roleTitle': 'Principal Builder & Architect',
        'company': 'NovaCloud Labs (Demo)',
        'topics': ['Portfolio Review', 'System Design', 'AI Workflows'],
        'sessionMinutes': 30,
        'totalImpactMinutes': 180,
        'completedSessions': 6,
        'averageRating': 4.9,
        'reviewCount': 6,
        'bio': 'Helping engineers sharpen portfolios, ship SaaS MVPs, and prep for staff interviews.',
        'availabilityNote': 'Tue & Thu 18:00–20:00 UTC',
        'isFictionalDemo': true,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    };
  }

  /// Writes all strictly fictional demo documents idempotently using Firestore batch.
  static Future<int> seedAll({
    required String ownerUid,
    required String ownerName,
  }) async {
    final fs = FirebaseFirestore.instance;
    final payloads = buildFictionalPayloads(ownerUid: ownerUid, ownerName: ownerName);
    final batch = fs.batch();
    for (final entry in payloads.entries) {
      final parts = entry.key.split('/');
      batch.set(fs.collection(parts[0]).doc(parts[1]), entry.value, SetOptions(merge: true));
    }
    await batch.commit();
    return payloads.length;
  }
}
