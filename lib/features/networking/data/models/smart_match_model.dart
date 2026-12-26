import 'package:cloud_firestore/cloud_firestore.dart';

/// Weekly 1:1 Smart Networking Match profile (inspired by Lunchclub).
class SmartMatchProfile {
  final String uid;
  final String name;
  final String? headline;
  final String goal; // 'Find a Co-Founder' | 'Mock Interview Partner' | 'Mentorship' | 'Hiring'
  final List<String> skills;
  final DateTime? updatedAt;

  const SmartMatchProfile({
    required this.uid,
    required this.name,
    this.headline,
    required this.goal,
    this.skills = const [],
    this.updatedAt,
  });

  factory SmartMatchProfile.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['updatedAt'];
    return SmartMatchProfile(
      uid: id.isNotEmpty ? id : ((map['uid'] as String?) ?? ''),
      name: (map['name'] as String?) ?? 'Builder',
      headline: map['headline'] as String?,
      goal: (map['goal'] as String?) ?? 'Mentorship',
      skills: (map['skills'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      updatedAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory SmartMatchProfile.fromDoc(DocumentSnapshot doc) =>
      SmartMatchProfile.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        if (headline != null) 'headline': headline,
        'goal': goal,
        'skills': skills,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}

class SmartMatchResult {
  final SmartMatchProfile peer;
  final int compatibilityPercent;
  final List<String> sharedSkills;
  final String icebreaker;

  const SmartMatchResult({
    required this.peer,
    required this.compatibilityPercent,
    required this.sharedSkills,
    required this.icebreaker,
  });
}

class SmartMatchService {
  static const List<String> goals = [
    'Find a Co-Founder',
    'Mock Interview Partner',
    'Mentorship',
    'Hiring / Referrals',
  ];

  /// Scores and ranks compatible peers for a 1:1 weekly virtual coffee chat.
  static List<SmartMatchResult> rankMatches({
    required SmartMatchProfile me,
    required List<SmartMatchProfile> pool,
  }) {
    final mySkills = me.skills.map((s) => s.trim().toLowerCase()).toSet();
    final results = <SmartMatchResult>[];

    for (final peer in pool) {
      if (peer.uid == me.uid) continue;
      final peerSkills = peer.skills.map((s) => s.trim().toLowerCase()).toSet();
      final shared = mySkills.intersection(peerSkills).toList();
      final sameGoal = peer.goal.toLowerCase() == me.goal.toLowerCase();

      int score = 35;
      if (sameGoal) score += 35;
      score += (shared.length * 10).clamp(0, 30);
      score = score.clamp(35, 99);

      final topic = shared.isNotEmpty ? shared.take(2).join(' & ') : peer.goal;
      final icebreaker =
          'Hey ${peer.name}! ConnectHub matched us for "${peer.goal}" — would love to grab a quick 15-min chat about $topic.';

      results.add(
        SmartMatchResult(
          peer: peer,
          compatibilityPercent: score,
          sharedSkills: shared,
          icebreaker: icebreaker,
        ),
      );
    }

    results.sort((a, b) => b.compatibilityPercent.compareTo(a.compatibilityPercent));
    return results;
  }
}
