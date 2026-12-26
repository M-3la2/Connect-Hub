import 'package:cloud_firestore/cloud_firestore.dart';

/// Candidate saved in a recruiter's shortlist (`users/{uid}/recruiter_shortlist`)
/// for side-by-side comparison (inspired by Toptal).
class ShortlistCandidateModel {
  final String id;
  final String candidateUid;
  final String name;
  final String headline;
  final List<String> skills;
  final int projectsCount;
  final int experienceCount;
  final String? verifiedWorkDomain;
  final String? portfolioUrl;
  final String? recruiterNotes;

  const ShortlistCandidateModel({
    required this.id,
    required this.candidateUid,
    required this.name,
    required this.headline,
    this.skills = const [],
    this.projectsCount = 0,
    this.experienceCount = 0,
    this.verifiedWorkDomain,
    this.portfolioUrl,
    this.recruiterNotes,
  });

  factory ShortlistCandidateModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    return ShortlistCandidateModel(
      id: id,
      candidateUid: (map['candidateUid'] as String?) ?? id,
      name: (map['name'] as String?) ?? 'Candidate',
      headline: (map['headline'] as String?) ?? '',
      skills: (map['skills'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      projectsCount: (map['projectsCount'] as num?)?.toInt() ?? 0,
      experienceCount: (map['experienceCount'] as num?)?.toInt() ?? 0,
      verifiedWorkDomain: map['verifiedWorkDomain'] as String?,
      portfolioUrl: map['portfolioUrl'] as String?,
      recruiterNotes: map['recruiterNotes'] as String?,
    );
  }

  factory ShortlistCandidateModel.fromDoc(DocumentSnapshot doc) =>
      ShortlistCandidateModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'candidateUid': candidateUid,
        'name': name,
        'headline': headline,
        'skills': skills,
        'projectsCount': projectsCount,
        'experienceCount': experienceCount,
        if (verifiedWorkDomain != null) 'verifiedWorkDomain': verifiedWorkDomain,
        if (portfolioUrl != null) 'portfolioUrl': portfolioUrl,
        if (recruiterNotes != null) 'recruiterNotes': recruiterNotes,
        'savedAt': FieldValue.serverTimestamp(),
      };
}
