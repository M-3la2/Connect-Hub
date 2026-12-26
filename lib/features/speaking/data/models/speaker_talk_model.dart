import 'package:cloud_firestore/cloud_firestore.dart';

/// Sessionize / Notist-style Tech Speaker Talk & CFP submission tracker.
class SpeakerTalkModel {
  final String id;
  final String title;
  final String eventName;
  final String eventDateLabel;
  final String cfpStatus; // Draft | Submitted | Accepted | Delivered
  final String abstractText;
  final String? slidesUrl;
  final String? videoUrl;

  const SpeakerTalkModel({
    required this.id,
    required this.title,
    required this.eventName,
    required this.eventDateLabel,
    this.cfpStatus = 'Delivered',
    this.abstractText = '',
    this.slidesUrl,
    this.videoUrl,
  });

  static const List<String> stages = ['Draft', 'Submitted', 'Accepted', 'Delivered'];

  String get nextCfpStatus {
    final idx = stages.indexOf(cfpStatus);
    if (idx < 0 || idx >= stages.length - 1) return stages.last;
    return stages[idx + 1];
  }

  factory SpeakerTalkModel.fromMap(Map<String, dynamic> map, String id) {
    return SpeakerTalkModel(
      id: id,
      title: (map['title'] ?? '').toString(),
      eventName: (map['eventName'] ?? '').toString(),
      eventDateLabel: (map['eventDateLabel'] ?? '').toString(),
      cfpStatus: (map['cfpStatus'] ?? 'Delivered').toString(),
      abstractText: (map['abstractText'] ?? '').toString(),
      slidesUrl: map['slidesUrl']?.toString(),
      videoUrl: map['videoUrl']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'eventName': eventName,
        'eventDateLabel': eventDateLabel,
        'cfpStatus': cfpStatus,
        'abstractText': abstractText,
        if (slidesUrl != null && slidesUrl!.isNotEmpty) 'slidesUrl': slidesUrl,
        if (videoUrl != null && videoUrl!.isNotEmpty) 'videoUrl': videoUrl,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
