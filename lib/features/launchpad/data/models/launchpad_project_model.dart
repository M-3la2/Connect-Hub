import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a project launched on the ConnectHub Weekly Project Launchpad
/// (inspired by Peerlist Launchpad).
class LaunchpadProjectModel {
  final String id;
  final String ownerUid;
  final String ownerName;
  final String? ownerAvatar;
  final String title;
  final String tagline;
  final String? projectUrl;
  final List<String> tags;
  final String weekKey; // e.g. '2026-W52'
  final List<String> upvoterIds;
  final int upvotesCount;
  final DateTime? launchedAt;

  const LaunchpadProjectModel({
    required this.id,
    required this.ownerUid,
    required this.ownerName,
    this.ownerAvatar,
    required this.title,
    required this.tagline,
    this.projectUrl,
    this.tags = const [],
    required this.weekKey,
    this.upvoterIds = const [],
    this.upvotesCount = 0,
    this.launchedAt,
  });

  bool hasUpvoted(String uid) => upvoterIds.contains(uid);

  /// Computes an ISO-like week identifier such as `2026-W52`.
  static String currentWeekKey([DateTime? date]) {
    final now = date ?? DateTime.now();
    final startOfYear = DateTime(now.year, 1, 1);
    final dayOfYear = now.difference(startOfYear).inDays + 1;
    final weekNumber = ((dayOfYear - now.weekday + 10) / 7).floor().clamp(1, 53);
    return '${now.year}-W${weekNumber.toString().padLeft(2, '0')}';
  }

  factory LaunchpadProjectModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawUpvoters = (map['upvoterIds'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final rawDate = map['launchedAt'];
    DateTime? parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate);
    }

    return LaunchpadProjectModel(
      id: id,
      ownerUid: (map['ownerUid'] as String?) ?? '',
      ownerName: (map['ownerName'] as String?) ?? 'Builder',
      ownerAvatar: map['ownerAvatar'] as String?,
      title: (map['title'] as String?) ?? '',
      tagline: (map['tagline'] as String?) ?? '',
      projectUrl: map['projectUrl'] as String?,
      tags: (map['tags'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      weekKey: (map['weekKey'] as String?) ?? currentWeekKey(),
      upvoterIds: rawUpvoters,
      upvotesCount: (map['upvotesCount'] as num?)?.toInt() ?? rawUpvoters.length,
      launchedAt: parsedDate,
    );
  }

  factory LaunchpadProjectModel.fromDoc(DocumentSnapshot doc) {
    return LaunchpadProjectModel.fromMap(
      doc.data() as Map<String, dynamic>? ?? {},
      id: doc.id,
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerUid': ownerUid,
        'ownerName': ownerName,
        if (ownerAvatar != null) 'ownerAvatar': ownerAvatar,
        'title': title,
        'tagline': tagline,
        if (projectUrl != null && projectUrl!.trim().isNotEmpty)
          'projectUrl': projectUrl!.trim(),
        'tags': tags,
        'weekKey': weekKey,
        'upvoterIds': upvoterIds,
        'upvotesCount': upvotesCount,
        'launchedAt': FieldValue.serverTimestamp(),
      };
}

/// Firestore service for ConnectHub's Weekly Project Launchpad.
class LaunchpadService {
  final FirebaseFirestore _firestore;

  LaunchpadService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('launchpad_projects');

  /// Streams projects launched in the given week, sorted by upvotes descending.
  Stream<List<LaunchpadProjectModel>> streamWeeklyLaunches({String? weekKey}) {
    final targetWeek = weekKey ?? LaunchpadProjectModel.currentWeekKey();
    return _col
        .where('weekKey', isEqualTo: targetWeek)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(LaunchpadProjectModel.fromDoc).toList();
      list.sort((a, b) => b.upvotesCount.compareTo(a.upvotesCount));
      return list;
    });
  }

  Future<void> launchProject({
    required String ownerUid,
    required String ownerName,
    String? ownerAvatar,
    required String title,
    required String tagline,
    String? projectUrl,
    List<String> tags = const [],
  }) async {
    final model = LaunchpadProjectModel(
      id: '',
      ownerUid: ownerUid,
      ownerName: ownerName,
      ownerAvatar: ownerAvatar,
      title: title.trim(),
      tagline: tagline.trim(),
      projectUrl: projectUrl?.trim(),
      tags: tags.take(5).toList(),
      weekKey: LaunchpadProjectModel.currentWeekKey(),
      upvoterIds: [ownerUid],
      upvotesCount: 1,
    );
    await _col.add(model.toMap());
  }

  Future<void> toggleUpvote({
    required String launchId,
    required String uid,
    required bool currentlyUpvoted,
  }) async {
    await _col.doc(launchId).update({
      'upvoterIds': currentlyUpvoted
          ? FieldValue.arrayRemove([uid])
          : FieldValue.arrayUnion([uid]),
      'upvotesCount': FieldValue.increment(currentlyUpvoted ? -1 : 1),
    });
  }
}
