import 'package:cloud_firestore/cloud_firestore.dart';

/// Hackathon or Startup MVP Team Finder listing (inspired by Devpost).
class TeamFinderPostModel {
  final String id;
  final String creatorUid;
  final String creatorName;
  final String title;
  final String eventOrGoal; // e.g. 'Global AI Hackathon' or 'SaaS MVP'
  final String description;
  final List<String> rolesNeeded;
  final List<String> techStack;
  final List<String> interestedUids;
  final DateTime? createdAt;

  const TeamFinderPostModel({
    required this.id,
    required this.creatorUid,
    required this.creatorName,
    required this.title,
    required this.eventOrGoal,
    required this.description,
    this.rolesNeeded = const [],
    this.techStack = const [],
    this.interestedUids = const [],
    this.createdAt,
  });

  bool isInterested(String uid) => interestedUids.contains(uid);

  factory TeamFinderPostModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    return TeamFinderPostModel(
      id: id,
      creatorUid: (map['creatorUid'] as String?) ?? '',
      creatorName: (map['creatorName'] as String?) ?? 'Builder',
      title: (map['title'] as String?) ?? '',
      eventOrGoal: (map['eventOrGoal'] as String?) ?? 'Hackathon',
      description: (map['description'] as String?) ?? '',
      rolesNeeded: (map['rolesNeeded'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      techStack: (map['techStack'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      interestedUids: (map['interestedUids'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      createdAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory TeamFinderPostModel.fromDoc(DocumentSnapshot doc) =>
      TeamFinderPostModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'creatorUid': creatorUid,
        'creatorName': creatorName,
        'title': title.trim(),
        'eventOrGoal': eventOrGoal.trim(),
        'description': description.trim(),
        'rolesNeeded': rolesNeeded,
        'techStack': techStack,
        'interestedUids': interestedUids,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

class TeamFinderService {
  final FirebaseFirestore _firestore;

  TeamFinderService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('team_finder_posts');

  Stream<List<TeamFinderPostModel>> streamPosts() {
    return _col
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map(TeamFinderPostModel.fromDoc).toList());
  }

  Future<void> createPost(TeamFinderPostModel post) async {
    await _col.add(post.toMap());
  }

  Future<void> toggleInterest({
    required String postId,
    required String uid,
    required bool currentlyInterested,
  }) async {
    await _col.doc(postId).update({
      'interestedUids': currentlyInterested
          ? FieldValue.arrayRemove([uid])
          : FieldValue.arrayUnion([uid]),
    });
  }
}
