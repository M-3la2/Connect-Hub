import 'package:cloud_firestore/cloud_firestore.dart';

/// TrustMRR / Indie Hackers-style Startup & Side-Project MRR Traction model.
class MrrProjectModel {
  final String id;
  final String founderUid;
  final String founderName;
  final String projectName;
  final String tagline;
  final double mrrUsd;
  final double momGrowthPercent;
  final int activeUsers;
  final bool openToAcquisition;
  final double? askingPriceUsd;
  final String? url;

  const MrrProjectModel({
    required this.id,
    required this.founderUid,
    required this.founderName,
    required this.projectName,
    required this.tagline,
    required this.mrrUsd,
    this.momGrowthPercent = 0,
    this.activeUsers = 0,
    this.openToAcquisition = false,
    this.askingPriceUsd,
    this.url,
  });

  double get arrUsd => mrrUsd * 12.0;

  double? get revenueMultiple {
    if (askingPriceUsd == null || arrUsd <= 0) return null;
    return double.parse((askingPriceUsd! / arrUsd).toStringAsFixed(1));
  }

  factory MrrProjectModel.fromMap(Map<String, dynamic> map, String id) {
    return MrrProjectModel(
      id: id,
      founderUid: (map['founderUid'] ?? '').toString(),
      founderName: (map['founderName'] ?? '').toString(),
      projectName: (map['projectName'] ?? '').toString(),
      tagline: (map['tagline'] ?? '').toString(),
      mrrUsd: (map['mrrUsd'] as num?)?.toDouble() ?? 0,
      momGrowthPercent: (map['momGrowthPercent'] as num?)?.toDouble() ?? 0,
      activeUsers: (map['activeUsers'] as num?)?.toInt() ?? 0,
      openToAcquisition: map['openToAcquisition'] == true,
      askingPriceUsd: (map['askingPriceUsd'] as num?)?.toDouble(),
      url: map['url']?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'founderUid': founderUid,
        'founderName': founderName,
        'projectName': projectName,
        'tagline': tagline,
        'mrrUsd': mrrUsd,
        'momGrowthPercent': momGrowthPercent,
        'activeUsers': activeUsers,
        'openToAcquisition': openToAcquisition,
        if (askingPriceUsd != null) 'askingPriceUsd': askingPriceUsd,
        if (url != null && url!.isNotEmpty) 'url': url,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
