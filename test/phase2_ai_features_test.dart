import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/core/services/connecthub_ai_client.dart';
import 'package:connecthub/features/portfolio/data/models/experience_model.dart';
import 'package:connecthub/features/portfolio/data/models/project_model.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/web_portfolio/models/portfolio_view_data.dart';
import 'package:connecthub/web_portfolio/theme/web_portfolio_theme_preset.dart';
import 'package:connecthub/web_portfolio/widgets/ask_portfolio_fab.dart';

void main() {
  final sampleSnapshot = {
    'uid': 'u1',
    'name': 'Mohamed Alaa',
    'headline': 'Flutter & AI Systems Engineer',
    'skills': ['Flutter', 'Dart', 'Firebase', 'FastAPI'],
    'projects': [
      {
        'title': 'ConnectHub',
        'description': 'AI social networking and web portfolio platform.',
        'technologies': ['Flutter', 'Firebase', 'FastAPI'],
      },
    ],
    'experience': [
      {
        'role': 'Senior Flutter Engineer',
        'company': 'Tech Labs',
      },
    ],
  };

  group('ConnectHubAiClient local grounded fallbacks', () {
    test('localAskFallback answers skills and projects strictly from snapshot', () {
      final skillsAns = ConnectHubAiClient.localAskFallback(
        'What are their top skills?',
        sampleSnapshot,
      );
      expect(skillsAns.answer, contains('Flutter'));
      expect(skillsAns.groundedFacts, isNotEmpty);

      final projAns = ConnectHubAiClient.localAskFallback(
        'What projects have they built?',
        sampleSnapshot,
      );
      expect(projAns.answer, contains('ConnectHub'));
    });

    test('localAtsFallback scores matched vs missing skills and builds cover letter', () {
      final res = ConnectHubAiClient.localAtsFallback(
        'Seeking a Flutter and Firebase engineer with Docker and Kubernetes experience.',
        sampleSnapshot,
      );
      expect(res.matchScore, inInclusiveRange(20, 96));
      expect(res.matchedSkills, contains('Flutter'));
      expect(res.missingSkills, contains('Docker'));
      expect(res.coverLetterDraft, contains('Mohamed Alaa'));
    });

    test('localSemanticSearchFallback ranks matching talent first', () {
      final matches = ConnectHubAiClient.localSemanticSearchFallback(
        'Flutter Firebase FastAPI',
        [
          {'uid': 'u2', 'name': 'Unrelated', 'skills': ['Photoshop']},
          sampleSnapshot,
        ],
      );
      expect(matches, hasLength(1));
      expect(matches.first.uid, 'u1');
      expect(matches.first.score, 100);
    });
  });

  group('AskPortfolioDialog widget', () {
    testWidgets('renders starter prompts and answers recruiter question', (tester) async {
      final data = PortfolioViewData(
        portfolioDocId: 'mohamed',
        user: const UserModel(
          uid: 'u1',
          name: 'Mohamed Alaa',
          email: 'm@example.com',
          headline: 'Flutter Engineer',
          skills: ['Flutter', 'Firebase'],
        ),
        projects: [
          ProjectModel(
            id: 'p1',
            title: 'ConnectHub',
            description: 'AI social network',
            technologies: const ['Flutter'],
          ),
        ],
        experiences: [
          ExperienceModel(
            id: 'e1',
            company: 'Tech Labs',
            role: 'Flutter Engineer',
            description: 'Built apps',
          ),
        ],
        educations: const [],
        certificates: const [],
        skills: const [SkillItem(name: 'Flutter', level: 0.95, category: 'Mobile')],
        stats: const [],
        roleTitles: const ['Flutter Engineer'],
      );

      final palette = WebPortfolioPalette.resolve(preset: PortfolioThemePreset.bentoGrid);
      // Point at an unreachable port so it deterministically exercises the grounded fallback
      final client = ConnectHubAiClient(baseUrl: 'http://127.0.0.1:1');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AskPortfolioDialog(
              data: data,
              palette: palette,
              aiClient: client,
            ),
          ),
        ),
      );

      expect(find.text("Ask Mohamed Alaa's Portfolio"), findsOneWidget);
      await tester.tap(find.text('What are their top technical skills?'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Flutter'), findsWidgets);
    });
  });
}
