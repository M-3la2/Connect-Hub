import 'package:cloud_firestore/cloud_firestore.dart';

/// Topic-based community ("Squad") inspired by daily.dev Squads.
class SquadModel {
  final String id;
  final String slug;
  final String name;
  final String description;
  final String category;
  final String creatorUid;
  final List<String> memberIds;
  final int membersCount;
  final DateTime? createdAt;

  const SquadModel({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.category,
    required this.creatorUid,
    this.memberIds = const [],
    this.membersCount = 0,
    this.createdAt,
  });

  bool isMember(String uid) => memberIds.contains(uid);

  factory SquadModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final members = (map['memberIds'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
    final rawDate = map['createdAt'];
    DateTime? parsedDate;
    if (rawDate is Timestamp) parsedDate = rawDate.toDate();
    if (rawDate is String) parsedDate = DateTime.tryParse(rawDate);

    return SquadModel(
      id: id,
      slug: (map['slug'] as String?) ?? id,
      name: (map['name'] as String?) ?? 'Squad',
      description: (map['description'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Engineering',
      creatorUid: (map['creatorUid'] as String?) ?? '',
      memberIds: members,
      membersCount: (map['membersCount'] as num?)?.toInt() ?? members.length,
      createdAt: parsedDate,
    );
  }

  factory SquadModel.fromDoc(DocumentSnapshot doc) =>
      SquadModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'slug': slug,
        'name': name,
        'description': description,
        'category': category,
        'creatorUid': creatorUid,
        'memberIds': memberIds,
        'membersCount': membersCount,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// Discussion post inside `squads/{squadId}/posts/{postId}`.
class SquadPostModel {
  final String id;
  final String authorUid;
  final String authorName;
  final String content;
  final DateTime? createdAt;

  const SquadPostModel({
    required this.id,
    required this.authorUid,
    required this.authorName,
    required this.content,
    this.createdAt,
  });

  factory SquadPostModel.fromDoc(DocumentSnapshot doc) {
    final map = doc.data() as Map<String, dynamic>? ?? {};
    final rawDate = map['createdAt'];
    return SquadPostModel(
      id: doc.id,
      authorUid: (map['authorUid'] as String?) ?? '',
      authorName: (map['authorName'] as String?) ?? 'Member',
      content: (map['content'] as String?) ?? '',
      createdAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }
}

/// Firestore service for ConnectHub Topic Squads.
class SquadsService {
  final FirebaseFirestore _firestore;

  SquadsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col => _firestore.collection('squads');

  Stream<List<SquadModel>> streamSquads() {
    return _col.snapshots().map((snap) {
      final list = snap.docs.map(SquadModel.fromDoc).toList();
      list.sort((a, b) => b.membersCount.compareTo(a.membersCount));
      return list;
    });
  }

  Future<void> createSquad({
    required String name,
    required String description,
    required String category,
    required String creatorUid,
  }) async {
    final slug = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    final squad = SquadModel(
      id: '',
      slug: slug.isEmpty ? 'squad' : slug,
      name: name.trim(),
      description: description.trim(),
      category: category.trim(),
      creatorUid: creatorUid,
      memberIds: [creatorUid],
      membersCount: 1,
    );
    await _col.add(squad.toMap());
  }

  Future<void> toggleMembership({
    required String squadId,
    required String uid,
    required bool isCurrentlyMember,
  }) async {
    await _col.doc(squadId).update({
      'memberIds': isCurrentlyMember
          ? FieldValue.arrayRemove([uid])
          : FieldValue.arrayUnion([uid]),
      'membersCount': FieldValue.increment(isCurrentlyMember ? -1 : 1),
    });
  }

  Stream<List<SquadPostModel>> streamPosts(String squadId) {
    return _col
        .doc(squadId)
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((s) => s.docs.map(SquadPostModel.fromDoc).toList());
  }

  Future<void> addPost({
    required String squadId,
    required String authorUid,
    required String authorName,
    required String content,
  }) async {
    await _col.doc(squadId).collection('posts').add({
      'authorUid': authorUid,
      'authorName': authorName,
      'content': content.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
