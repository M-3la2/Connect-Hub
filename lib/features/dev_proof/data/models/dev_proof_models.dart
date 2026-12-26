import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';

/// Module 2: Technical Q&A with reputation, accepted solution, and staleness detection.
class TechQuestionModel {
  final String id;
  final String authorUid;
  final String authorName;
  final String title;
  final String body;
  final List<String> tags;
  final int votes;
  final bool hasAcceptedAnswer;
  final bool smeVerified;
  final DateTime updatedAt;

  const TechQuestionModel({
    required this.id,
    required this.authorUid,
    required this.authorName,
    required this.title,
    required this.body,
    this.tags = const [],
    this.votes = 0,
    this.hasAcceptedAnswer = false,
    this.smeVerified = false,
    required this.updatedAt,
  });

  /// Flags answers older than 180 days as potentially stale for SME review.
  bool isStaleAt(DateTime now) => now.difference(updatedAt).inDays > 180;

  Map<String, dynamic> toMap() => {
        'authorUid': authorUid,
        'authorName': authorName,
        'title': title,
        'body': body,
        'tags': tags,
        'votes': votes,
        'hasAcceptedAnswer': hasAcceptedAnswer,
        'smeVerified': smeVerified,
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  factory TechQuestionModel.fromMap(Map<String, dynamic> map, String id) {
    final ts = map['updatedAt'];
    return TechQuestionModel(
      id: id,
      authorUid: (map['authorUid'] ?? '').toString(),
      authorName: (map['authorName'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      body: (map['body'] ?? '').toString(),
      tags: List<String>.from(map['tags'] ?? const []),
      votes: (map['votes'] as num?)?.toInt() ?? 0,
      hasAcceptedAnswer: map['hasAcceptedAnswer'] == true,
      smeVerified: map['smeVerified'] == true,
      updatedAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}

/// Auditable Elo-style rating update for timed coding contests.
class ContestEloCalculator {
  static int updatedRating({
    required int currentRating,
    required int opponentAvgRating,
    required double actualScore, // 1.0 win, 0.5 draw, 0.0 loss
    int kFactor = 32,
  }) {
    final expected = 1.0 / (1.0 + math.pow(10.0, (opponentAvgRating - currentRating) / 400.0));
    return (currentRating + kFactor * (actualScore - expected)).round();
  }
}

/// CI / Test Coverage / Security Audit Badge with explicit stale/unavailable handling.
class RepoAuditBadge {
  final String repoName;
  final String ciStatus; // passing | failing | unavailable
  final double? coveragePercent;
  final String securityStatus; // clean | alerts | unavailable
  final DateTime lastCheckedAt;

  const RepoAuditBadge({
    required this.repoName,
    required this.ciStatus,
    this.coveragePercent,
    required this.securityStatus,
    required this.lastCheckedAt,
  });

  bool isStaleAt(DateTime now) => now.difference(lastCheckedAt).inDays >= 14;
}

/// ML Dataset, Model & Benchmark Card for reproducibility.
class MlModelCard {
  final String id;
  final String name;
  final String version;
  final String dataset;
  final String metricName;
  final double metricValue;
  final String? notebookUrl;

  const MlModelCard({
    required this.id,
    required this.name,
    required this.version,
    required this.dataset,
    required this.metricName,
    required this.metricValue,
    this.notebookUrl,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'version': version,
        'dataset': dataset,
        'metricName': metricName,
        'metricValue': metricValue,
        if (notebookUrl != null && notebookUrl!.isNotEmpty) 'notebookUrl': notebookUrl,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
