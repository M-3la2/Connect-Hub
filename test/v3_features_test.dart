import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/core/services/connecthub_ai_client.dart';
import 'package:connecthub/features/articles/data/models/article_model.dart';
import 'package:connecthub/features/hackathons/data/models/team_finder_model.dart';
import 'package:connecthub/features/portfolio/services/builder_reputation_service.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

void main() {
  group('TeamFinderPostModel & ArticleModel', () {
    test('TeamFinderPostModel parses roles and tracks interested builders', () {
      final post = TeamFinderPostModel.fromMap({
        'creatorUid': 'u1',
        'creatorName': 'Mohamed Alaa',
        'title': 'AI Study Copilot',
        'eventOrGoal': 'Global AI Hackathon',
        'description': 'Building a real-time voice tutor',
        'rolesNeeded': ['UI Designer', 'ML Engineer'],
        'techStack': ['Flutter', 'FastAPI'],
        'interestedUids': ['u1', 'u2'],
      }, id: 'tf-1');

      expect(post.isInterested('u2'), isTrue);
      expect(post.isInterested('u3'), isFalse);
      expect(post.rolesNeeded, contains('ML Engineer'));
    });

    test('ArticleModel estimates reading time accurately', () {
      expect(ArticleModel.estimateReadMinutes('Short intro text'), 1);
      final longBody = List.filled(450, 'flutter').join(' ');
      expect(ArticleModel.estimateReadMinutes(longBody), 3);
    });
  });

  group('BuilderReputationService & v3 AI Fallbacks', () {
    test('calculates builder score, tier, streak, and badges', () {
      const user = UserModel(
        uid: 'u1',
        name: 'Mohamed Alaa',
        email: 'm@company.com',
        websiteGenerated: true,
        isWorkVerified: true,
        verifiedWorkDomain: 'company.com',
      );

      final rep = BuilderReputationService.calculate(
        user: user,
        projectsCount: 4,
        experiencesCount: 2,
        articlesCount: 2,
        endorsementsCount: 3,
      );

      expect(rep.score, greaterThanOrEqualTo(800));
      expect(rep.tier, 'Staff Legend');
      expect(rep.streakWeeks, greaterThanOrEqualTo(6));
      expect(rep.earnedBadges, containsAll(['Live Web Portfolio', 'Verified Workplace', 'Prolific Shipper', 'Tech Writer', 'Peer Endorsed']));
    });

    test('localSalaryNegotiation and localCareerRoadmap produce structured plans', () {
      final plan = ConnectHubAiClient.localSalaryNegotiation(
        role: 'Senior Flutter Engineer',
        location: 'Remote',
        offeredBaseUsd: 120000,
        yearsExperience: 4,
      );
      expect(plan.suggestedCounterBaseUsd, greaterThan(120000));
      expect(plan.negotiationEmailScript, contains('Senior Flutter Engineer'));

      final roadmap = ConnectHubAiClient.localCareerRoadmap('Staff AI Architect');
      expect(roadmap, hasLength(4));
      expect(roadmap.first.weekRange, 'Weeks 1-3');
    });
  });
}
