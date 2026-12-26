import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Single actionable step in the All-Star Portfolio Strength checklist.
class ProfileStrengthStep {
  final String id;
  final String label;
  final bool completed;
  final int points;

  const ProfileStrengthStep({
    required this.id,
    required this.label,
    required this.completed,
    required this.points,
  });
}

class ProfileStrengthReport {
  final int percent;
  final String level;
  final List<ProfileStrengthStep> steps;

  const ProfileStrengthReport({
    required this.percent,
    required this.level,
    required this.steps,
  });

  List<ProfileStrengthStep> get missingSteps =>
      steps.where((s) => !s.completed).toList();
}

/// Evaluates portfolio completeness from 0% to 100% (inspired by LinkedIn All-Star).
class ProfileStrengthService {
  static ProfileStrengthReport evaluate(UserModel user) {
    final steps = <ProfileStrengthStep>[
      ProfileStrengthStep(
        id: 'headline',
        label: 'Add a professional headline',
        completed: user.headline != null && user.headline!.trim().isNotEmpty,
        points: 15,
      ),
      ProfileStrengthStep(
        id: 'about',
        label: 'Write your About / Bio summary',
        completed: (user.about?.trim().isNotEmpty == true) ||
            (user.bio?.trim().isNotEmpty == true),
        points: 15,
      ),
      ProfileStrengthStep(
        id: 'skills',
        label: 'Add at least 3 core skills',
        completed: user.skills.length >= 3,
        points: 15,
      ),
      ProfileStrengthStep(
        id: 'social',
        label: 'Link GitHub or LinkedIn',
        completed: user.socialLinks.isNotEmpty,
        points: 15,
      ),
      ProfileStrengthStep(
        id: 'website',
        label: 'Publish your live Web Portfolio',
        completed: user.websiteGenerated,
        points: 20,
      ),
      ProfileStrengthStep(
        id: 'verified',
        label: 'Verify your corporate/university email',
        completed: user.isWorkVerified,
        points: 10,
      ),
      ProfileStrengthStep(
        id: 'availability',
        label: 'Set live availability or Sponsor link',
        completed: (user.availabilityStatus?.trim().isNotEmpty == true) ||
            (user.sponsorUrl?.trim().isNotEmpty == true),
        points: 10,
      ),
    ];

    final earned = steps.where((s) => s.completed).fold<int>(0, (sum, s) => sum + s.points);
    final pct = earned.clamp(0, 100);
    final level = pct >= 90
        ? 'All-Star'
        : (pct >= 65 ? 'Strong' : (pct >= 35 ? 'Intermediate' : 'Getting Started'));

    return ProfileStrengthReport(percent: pct, level: level, steps: steps);
  }
}
