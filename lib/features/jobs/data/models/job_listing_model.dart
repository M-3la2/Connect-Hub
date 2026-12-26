import 'package:cloud_firestore/cloud_firestore.dart';

/// Transparent startup job listing inspired by Wellfound (AngelList Talent).
class JobListingModel {
  final String id;
  final String posterUid;
  final String company;
  final String role;
  final String salaryRange;
  final String? equityRange;
  final String location;
  final bool isRemote;
  final String description;
  final List<String> requiredSkills;
  final List<String> applicantIds;
  final DateTime? createdAt;

  const JobListingModel({
    required this.id,
    required this.posterUid,
    required this.company,
    required this.role,
    required this.salaryRange,
    this.equityRange,
    required this.location,
    this.isRemote = true,
    required this.description,
    this.requiredSkills = const [],
    this.applicantIds = const [],
    this.createdAt,
  });

  bool hasApplied(String uid) => applicantIds.contains(uid);

  /// Computes an instant 0–100 skill match score against a candidate's verified skills.
  int computeMatchPercent(List<String> candidateSkills) {
    if (requiredSkills.isEmpty) return 75;
    final lowerCand = candidateSkills.map((s) => s.trim().toLowerCase()).toSet();
    int matched = 0;
    for (final req in requiredSkills) {
      final clean = req.trim().toLowerCase();
      if (lowerCand.any((c) => c == clean || c.contains(clean) || clean.contains(c))) {
        matched++;
      }
    }
    return ((matched / requiredSkills.length) * 100).round().clamp(10, 100);
  }

  factory JobListingModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    return JobListingModel(
      id: id,
      posterUid: (map['posterUid'] as String?) ?? '',
      company: (map['company'] as String?) ?? '',
      role: (map['role'] as String?) ?? '',
      salaryRange: (map['salaryRange'] as String?) ?? 'Competitive',
      equityRange: map['equityRange'] as String?,
      location: (map['location'] as String?) ?? 'Remote',
      isRemote: (map['isRemote'] as bool?) ?? true,
      description: (map['description'] as String?) ?? '',
      requiredSkills: (map['requiredSkills'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      applicantIds: (map['applicantIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      createdAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory JobListingModel.fromDoc(DocumentSnapshot doc) =>
      JobListingModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'posterUid': posterUid,
        'company': company.trim(),
        'role': role.trim(),
        'salaryRange': salaryRange.trim(),
        if (equityRange != null && equityRange!.trim().isNotEmpty)
          'equityRange': equityRange!.trim(),
        'location': location.trim(),
        'isRemote': isRemote,
        'description': description.trim(),
        'requiredSkills': requiredSkills,
        'applicantIds': applicantIds,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// Firestore service for ConnectHub Startup Jobs & 1-Click Verified Applications.
class JobsBoardService {
  final FirebaseFirestore _firestore;

  JobsBoardService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col => _firestore.collection('jobs');

  Stream<List<JobListingModel>> streamJobs() {
    return _col
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map(JobListingModel.fromDoc).toList());
  }

  Future<void> postJob(JobListingModel job) async {
    await _col.add(job.toMap());
  }

  Future<void> applyWithVerifiedPortfolio({
    required String jobId,
    required String applicantUid,
    required String applicantName,
    required String applicantEmail,
    String? portfolioUrl,
    required int matchPercent,
  }) async {
    await _col.doc(jobId).collection('applications').doc(applicantUid).set({
      'applicantUid': applicantUid,
      'applicantName': applicantName,
      'applicantEmail': applicantEmail,
      if (portfolioUrl != null && portfolioUrl.isNotEmpty) 'portfolioUrl': portfolioUrl,
      'matchPercent': matchPercent,
      'appliedAt': FieldValue.serverTimestamp(),
    });
    await _col.doc(jobId).update({
      'applicantIds': FieldValue.arrayUnion([applicantUid]),
    });
  }
}
