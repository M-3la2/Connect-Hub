import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/features/milestones/data/models/milestone_model.dart';
import 'package:connecthub/features/portfolio/services/profile_strength_service.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

void main() {
  group('ProfileStrengthService', () {
    test('scores empty user low and complete user as 100% All-Star', () {
      const emptyUser = UserModel(uid: 'u0', name: 'New User', email: 'n@example.com');
      final low = ProfileStrengthService.evaluate(emptyUser);
      expect(low.percent, 0);
      expect(low.level, 'Getting Started');
      expect(low.missingSteps, isNotEmpty);

      const allStarUser = UserModel(
        uid: 'u1',
        name: 'Mohamed Alaa',
        email: 'm@company.com',
        headline: 'Flutter & AI Systems Engineer',
        about: 'Building scalable mobile and AI products.',
        skills: ['Flutter', 'FastAPI', 'Firebase'],
        socialLinks: SocialLinksModel(github: 'https://github.com/mohamed'),
        websiteGenerated: true,
        isWorkVerified: true,
        verifiedWorkDomain: 'company.com',
        availabilityStatus: 'Open to Full-Time',
        sponsorUrl: 'https://github.com/sponsors/mohamed',
      );
      final high = ProfileStrengthService.evaluate(allStarUser);
      expect(high.percent, 100);
      expect(high.level, 'All-Star');
      expect(high.missingSteps, isEmpty);
    });
  });

  group('BuilderMilestoneModel & UserModel v9 fields', () {
    test('parses Build-in-Public milestone and sponsor/availability fields', () {
      final milestone = BuilderMilestoneModel.fromMap({
        'authorUid': 'u1',
        'authorName': 'Mohamed Alaa',
        'category': 'Revenue',
        'title': 'Crossed \$1k MRR!',
        'metricHighlight': '\$1,000 MRR',
        'story': 'Shipped consistently every week.',
        'cheerCount': 24,
      }, id: 'm1');

      expect(milestone.category, 'Revenue');
      expect(milestone.cheerCount, 24);

      final user = UserModel.fromMap({
        'uid': 'u1',
        'name': 'Mohamed Alaa',
        'email': 'm@example.com',
        'sponsorUrl': 'https://buymeacoffee.com/mohamed',
        'availabilityStatus': 'Open to Freelance',
        'timezoneLabel': 'UTC+2',
      });
      expect(user.sponsorUrl, 'https://buymeacoffee.com/mohamed');
      expect(user.availabilityStatus, 'Open to Freelance');
      expect(user.timezoneLabel, 'UTC+2');
    });
  });
}
