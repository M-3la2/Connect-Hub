import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Calculated reputation metrics for a ConnectHub builder
/// (inspired by Product Hunt Maker Streaks & daily.dev Reputation).
class BuilderReputation {
  final int score; // 0–1000
  final String tier;
  final int streakWeeks;
  final List<String> earnedBadges;

  const BuilderReputation({
    required this.score,
    required this.tier,
    required this.streakWeeks,
    this.earnedBadges = const [],
  });
}

class BuilderReputationService {
  static BuilderReputation calculate({
    required UserModel user,
    required int projectsCount,
    required int experiencesCount,
    required int articlesCount,
    required int endorsementsCount,
  }) {
    int score = 100;
    final badges = <String>[];

    if (user.websiteGenerated) {
      score += 120;
      badges.add('Live Web Portfolio');
    }
    if (user.isWorkVerified) {
      score += 150;
      badges.add('Verified Workplace');
    }

    score += (projectsCount * 65).clamp(0, 260);
    if (projectsCount >= 3) badges.add('Prolific Shipper');

    score += (experiencesCount * 45).clamp(0, 135);
    score += (articlesCount * 45).clamp(0, 135);
    if (articlesCount >= 1) badges.add('Tech Writer');

    score += (endorsementsCount * 35).clamp(0, 100);
    if (endorsementsCount >= 2) badges.add('Peer Endorsed');

    score = score.clamp(0, 1000);

    final tier = score >= 800
        ? 'Staff Legend'
        : (score >= 600
            ? 'Pro Architect'
            : (score >= 350 ? 'Verified Builder' : 'Rising Builder'));

    final streakWeeks = (projectsCount + articlesCount + (user.websiteGenerated ? 1 : 0))
        .clamp(1, 52);

    return BuilderReputation(
      score: score,
      tier: tier,
      streakWeeks: streakWeeks,
      earnedBadges: badges,
    );
  }
}
