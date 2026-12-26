import 'package:cloud_firestore/cloud_firestore.dart';

/// Module 1: Live Audio Room / Industry AMA / Video Webinar model.
class AudioRoomModel {
  final String id;
  final String hostUid;
  final String hostName;
  final String title;
  final String topic;
  final String mode; // audio_ama | video_webinar | drop_in_voice
  final bool recordingEnabled;
  final bool isLive;
  final List<String> participantUids;
  final String? replayUrl;
  final DateTime? createdAt;

  const AudioRoomModel({
    required this.id,
    required this.hostUid,
    required this.hostName,
    required this.title,
    required this.topic,
    this.mode = 'audio_ama',
    this.recordingEnabled = false,
    this.isLive = true,
    this.participantUids = const [],
    this.replayUrl,
    this.createdAt,
  });

  factory AudioRoomModel.fromMap(Map<String, dynamic> map, String id) {
    final ts = map['createdAt'];
    return AudioRoomModel(
      id: id,
      hostUid: (map['hostUid'] ?? '').toString(),
      hostName: (map['hostName'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      topic: (map['topic'] ?? '').toString(),
      mode: (map['mode'] ?? 'audio_ama').toString(),
      recordingEnabled: map['recordingEnabled'] == true,
      isLive: map['isLive'] != false,
      participantUids: List<String>.from(map['participantUids'] ?? const []),
      replayUrl: map['replayUrl']?.toString(),
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  Map<String, dynamic> toMap() => {
        'hostUid': hostUid,
        'hostName': hostName,
        'title': title,
        'topic': topic,
        'mode': mode,
        'recordingEnabled': recordingEnabled,
        'isLive': isLive,
        'participantUids': participantUids,
        if (replayUrl != null && replayUrl!.isNotEmpty) 'replayUrl': replayUrl,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// Rich Company & Team Page with culture video, stack, followers, and coffee-chat availability.
class CompanyPageModel {
  final String id;
  final String adminUid;
  final String name;
  final String headcountBand;
  final String mission;
  final String? cultureVideoUrl;
  final List<String> techStack;
  final List<String> followerUids;
  final bool coffeeVisitsOpen;
  final int openRolesCount;

  const CompanyPageModel({
    required this.id,
    required this.adminUid,
    required this.name,
    required this.headcountBand,
    required this.mission,
    this.cultureVideoUrl,
    this.techStack = const [],
    this.followerUids = const [],
    this.coffeeVisitsOpen = true,
    this.openRolesCount = 0,
  });

  factory CompanyPageModel.fromMap(Map<String, dynamic> map, String id) {
    return CompanyPageModel(
      id: id,
      adminUid: (map['adminUid'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      headcountBand: (map['headcountBand'] ?? '11–50').toString(),
      mission: (map['mission'] ?? '').toString(),
      cultureVideoUrl: map['cultureVideoUrl']?.toString(),
      techStack: List<String>.from(map['techStack'] ?? const []),
      followerUids: List<String>.from(map['followerUids'] ?? const []),
      coffeeVisitsOpen: map['coffeeVisitsOpen'] != false,
      openRolesCount: (map['openRolesCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'adminUid': adminUid,
        'name': name,
        'headcountBand': headcountBand,
        'mission': mission,
        if (cultureVideoUrl != null && cultureVideoUrl!.isNotEmpty) 'cultureVideoUrl': cultureVideoUrl,
        'techStack': techStack,
        'followerUids': followerUids,
        'coffeeVisitsOpen': coffeeVisitsOpen,
        'openRolesCount': openRolesCount,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}

/// Premium Intro / InMail Credit message with configurable guaranteed-response refund.
class InMailCreditMessage {
  final String id;
  final String senderUid;
  final String recipientName;
  final String subject;
  final String body;
  final int guaranteedResponseHours;
  final bool responded;
  final DateTime sentAt;

  const InMailCreditMessage({
    required this.id,
    required this.senderUid,
    required this.recipientName,
    required this.subject,
    required this.body,
    this.guaranteedResponseHours = 72,
    this.responded = false,
    required this.sentAt,
  });

  bool isRefundEligibleAt(DateTime now) {
    if (responded) return false;
    return now.isAfter(sentAt.add(Duration(hours: guaranteedResponseHours)));
  }

  Map<String, dynamic> toMap() => {
        'senderUid': senderUid,
        'recipientName': recipientName,
        'subject': subject,
        'body': body,
        'guaranteedResponseHours': guaranteedResponseHours,
        'responded': responded,
        'sentAt': Timestamp.fromDate(sentAt),
      };

  factory InMailCreditMessage.fromMap(Map<String, dynamic> map, String id) {
    final ts = map['sentAt'];
    return InMailCreditMessage(
      id: id,
      senderUid: (map['senderUid'] ?? '').toString(),
      recipientName: (map['recipientName'] ?? '').toString(),
      subject: (map['subject'] ?? '').toString(),
      body: (map['body'] ?? '').toString(),
      guaranteedResponseHours: (map['guaranteedResponseHours'] as num?)?.toInt() ?? 72,
      responded: map['responded'] == true,
      sentAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}

/// Weighted Skill Endorsement with transparent seniority & verified-domain multiplier.
class WeightedEndorsementCalculator {
  static double computeWeight({
    required String seniority, // Junior | Mid | Senior | Staff | Executive
    required bool verifiedDomain,
  }) {
    final base = switch (seniority) {
      'Executive' => 2.5,
      'Staff' => 2.0,
      'Senior' => 1.5,
      'Mid' => 1.2,
      _ => 1.0,
    };
    return double.parse((base * (verifiedDomain ? 1.25 : 1.0)).toStringAsFixed(2));
  }
}

/// Granular Job Flexibility Preferences.
class JobFlexibilityPrefs {
  final bool fourDayWeek;
  final bool flexitime;
  final bool partTime;
  final bool miniJobs;
  final bool careerChangerFriendly;

  const JobFlexibilityPrefs({
    this.fourDayWeek = false,
    this.flexitime = true,
    this.partTime = false,
    this.miniJobs = false,
    this.careerChangerFriendly = false,
  });

  Map<String, dynamic> toMap() => {
        'fourDayWeek': fourDayWeek,
        'flexitime': flexitime,
        'partTime': partTime,
        'miniJobs': miniJobs,
        'careerChangerFriendly': careerChangerFriendly,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory JobFlexibilityPrefs.fromMap(Map<String, dynamic> map) {
    return JobFlexibilityPrefs(
      fourDayWeek: map['fourDayWeek'] == true,
      flexitime: map['flexitime'] != false,
      partTime: map['partTime'] == true,
      miniJobs: map['miniJobs'] == true,
      careerChangerFriendly: map['careerChangerFriendly'] == true,
    );
  }
}
