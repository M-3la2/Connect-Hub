import 'package:cloud_firestore/cloud_firestore.dart';

/// Tech meetup, workshop, or demo day event (inspired by Luma `lu.ma`).
class TechEventModel {
  final String id;
  final String hostUid;
  final String hostName;
  final String title;
  final String description;
  final String dateLabel; // e.g. 'Sat, Dec 28 • 7:00 PM'
  final String locationOrLink;
  final bool isOnline;
  final List<String> attendeeIds;
  final DateTime? createdAt;

  const TechEventModel({
    required this.id,
    required this.hostUid,
    required this.hostName,
    required this.title,
    required this.description,
    required this.dateLabel,
    required this.locationOrLink,
    this.isOnline = true,
    this.attendeeIds = const [],
    this.createdAt,
  });

  bool isAttending(String uid) => attendeeIds.contains(uid);

  String ticketCodeFor(String uid) {
    final shortEvent = id.length >= 4 ? id.substring(0, 4).toUpperCase() : 'EVNT';
    final shortUid = uid.length >= 4 ? uid.substring(0, 4).toUpperCase() : 'USER';
    return 'CH-TICKET-$shortEvent-$shortUid';
  }

  factory TechEventModel.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    return TechEventModel(
      id: id,
      hostUid: (map['hostUid'] as String?) ?? '',
      hostName: (map['hostName'] as String?) ?? 'Host',
      title: (map['title'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      dateLabel: (map['dateLabel'] as String?) ?? 'Upcoming',
      locationOrLink: (map['locationOrLink'] as String?) ?? 'Online',
      isOnline: (map['isOnline'] as bool?) ?? true,
      attendeeIds: (map['attendeeIds'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      createdAt: rawDate is Timestamp ? rawDate.toDate() : null,
    );
  }

  factory TechEventModel.fromDoc(DocumentSnapshot doc) =>
      TechEventModel.fromMap(doc.data() as Map<String, dynamic>? ?? {}, id: doc.id);

  Map<String, dynamic> toMap() => {
        'hostUid': hostUid,
        'hostName': hostName,
        'title': title.trim(),
        'description': description.trim(),
        'dateLabel': dateLabel.trim(),
        'locationOrLink': locationOrLink.trim(),
        'isOnline': isOnline,
        'attendeeIds': attendeeIds,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
