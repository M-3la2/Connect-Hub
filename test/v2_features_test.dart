import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/core/services/connecthub_ai_client.dart';
import 'package:connecthub/features/jobs/data/models/job_listing_model.dart';
import 'package:connecthub/features/portfolio/data/models/project_model.dart';
import 'package:connecthub/features/portfolio/data/models/service_package_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/connect_card_sheet.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/squads/data/models/squad_model.dart';

void main() {
  group('ConnectCardWidget', () {
    testWidgets('renders verified badge, work domain, skills, and QR code', (tester) async {
      const user = UserModel(
        uid: 'u1',
        name: 'Mohamed Alaa',
        email: 'm@company.com',
        headline: 'Flutter & AI Engineer',
        skills: ['Flutter', 'FastAPI', 'Firebase'],
        verifiedWorkDomain: 'company.com',
        isWorkVerified: true,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: ConnectCardWidget(
                user: user,
                portfolioUrl: 'https://connecthub-hub-2026.web.app/#/portfolio/mohamed',
              ),
            ),
          ),
        ),
      );

      expect(find.text('CONNECTHUB VERIFIED'), findsOneWidget);
      expect(find.text('Mohamed Alaa'), findsOneWidget);
      expect(find.text('@company.com'), findsOneWidget);
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });
  });

  group('ProjectModel Interactive Case Study Embeds', () {
    test('serializes and deserializes demoVideoUrl and impactMetric', () {
      final project = ProjectModel.fromMap({
        'title': 'ConnectHub',
        'description': 'AI career network',
        'demoVideoUrl': 'https://loom.com/share/demo123',
        'impactMetric': '42% faster load time',
      }, id: 'p1');

      expect(project.demoVideoUrl, 'https://loom.com/share/demo123');
      expect(project.impactMetric, '42% faster load time');

      final map = project.toMap();
      expect(map['demoVideoUrl'], 'https://loom.com/share/demo123');
      expect(map['impactMetric'], '42% faster load time');
    });
  });

  group('SquadModel & ServicePackageModel', () {
    test('SquadModel tracks membership and counts', () {
      final squad = SquadModel.fromMap({
        'slug': 'flutter-devs',
        'name': '#FlutterDevs',
        'description': 'Flutter builders worldwide',
        'category': 'Flutter & Mobile',
        'creatorUid': 'u1',
        'memberIds': ['u1', 'u2'],
        'membersCount': 2,
      }, id: 'sq-1');

      expect(squad.isMember('u1'), isTrue);
      expect(squad.isMember('u3'), isFalse);
      expect(squad.membersCount, 2);
    });

    test('ServicePackageModel formats free and paid pricing cleanly', () {
      const freePkg = ServicePackageModel(
        id: 's1',
        title: '15-min Coffee Chat',
        description: 'Career Q&A',
        priceUsd: 0,
      );
      const paidPkg = ServicePackageModel(
        id: 's2',
        title: 'Architecture Review',
        description: 'Deep dive',
        priceUsd: 75,
      );

      expect(freePkg.formattedPrice, 'Free');
      expect(paidPkg.formattedPrice, '\$75');
    });
  });

  group('JobListingModel & Mock Interview Coach fallbacks', () {
    test('JobListingModel computes accurate skill match percentage', () {
      const job = JobListingModel(
        id: 'j1',
        posterUid: 'founder-1',
        company: 'Acme AI',
        role: 'Senior Flutter Engineer',
        salaryRange: '\$120k-\$150k',
        equityRange: '0.25%',
        location: 'Remote',
        description: 'Build Flutter + AI products',
        requiredSkills: ['Flutter', 'Dart', 'Firebase', 'Docker'],
      );

      expect(job.computeMatchPercent(['Flutter', 'Dart', 'Firebase']), 75);
      expect(job.computeMatchPercent(['Flutter', 'Dart', 'Firebase', 'Docker']), 100);
    });

    test('ConnectHubAiClient mock interview fallbacks generate questions and score answers', () {
      final qs = ConnectHubAiClient.localMockInterviewQuestions(
        'Flutter Engineer',
        {
          'skills': ['Flutter', 'Firebase'],
          'projects': [
            {'title': 'ConnectHub'},
          ],
        },
        numQuestions: 3,
      );
      expect(qs, hasLength(3));
      expect(qs.first.question, contains('ConnectHub'));

      final eval = ConnectHubAiClient.localEvaluateInterviewAnswer(
        'Flutter Engineer',
        'I refactored our Firestore listeners and cut latency by 40% for 10000 users.',
      );
      expect(eval.score, greaterThanOrEqualTo(60));
      expect(eval.strengths, isNotEmpty);
      expect(eval.sampleStrongAnswer, isNotEmpty);
    });
  });
}
