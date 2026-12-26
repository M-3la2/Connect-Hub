import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/features/launchpad/data/models/launchpad_project_model.dart';
import 'package:connecthub/features/portfolio/data/models/endorsement_model.dart';
import 'package:connecthub/features/portfolio/services/github/github_import_service.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

void main() {
  group('GitHubImportService & GitHubRepoSummary', () {
    test('normalizes GitHub handles and profile URLs', () {
      expect(GitHubImportService.normalizeUsername('https://github.com/octocat/'), 'octocat');
      expect(GitHubImportService.normalizeUsername('https://www.github.com/mohamedalaa'), 'mohamedalaa');
      expect(GitHubImportService.normalizeUsername('@dev_user'), 'dev_user');
    });

    test('converts GitHubRepoSummary JSON to ProjectModel with language + topics', () {
      final repo = GitHubRepoSummary.fromJson({
        'name': 'connecthub',
        'full_name': 'mohamed/connecthub',
        'description': 'AI portfolio and social network',
        'html_url': 'https://github.com/mohamed/connecthub',
        'homepage': 'https://connecthub.web.app',
        'language': 'Dart',
        'topics': ['flutter', 'firebase', 'gemini'],
        'stargazers_count': 42,
        'fork': false,
      });

      final project = repo.toProjectModel(id: 'gh-1');
      expect(project.title, 'connecthub');
      expect(project.githubUrl, 'https://github.com/mohamed/connecthub');
      expect(project.projectUrl, 'https://connecthub.web.app');
      expect(project.technologies, containsAll(['Dart', 'flutter', 'firebase', 'gemini']));
      expect(project.isFeatured, isTrue);
    });
  });

  group('LaunchpadProjectModel', () {
    test('generates ISO-like week keys and parses upvotes accurately', () {
      final key = LaunchpadProjectModel.currentWeekKey(DateTime(2026, 12, 21));
      expect(key, matches(RegExp(r'^2026-W\d{2}$')));

      final model = LaunchpadProjectModel.fromMap({
        'ownerUid': 'u1',
        'ownerName': 'Mohamed Alaa',
        'title': 'ConnectHub',
        'tagline': 'AI CV to Web Portfolio',
        'weekKey': key,
        'upvoterIds': ['u1', 'u2'],
        'upvotesCount': 2,
      }, id: 'l1');

      expect(model.hasUpvoted('u1'), isTrue);
      expect(model.hasUpvoted('u3'), isFalse);
      expect(model.upvotesCount, 2);
    });
  });

  group('WorkEmailVerifier & EndorsementModel', () {
    test('accepts corporate domains and rejects free consumer email providers', () {
      expect(WorkEmailVerifier.extractCorporateDomain('alex@stripe.com'), 'stripe.com');
      expect(WorkEmailVerifier.extractCorporateDomain('sara@cairo.edu.eg'), 'cairo.edu.eg');

      expect(
        () => WorkEmailVerifier.extractCorporateDomain('alex@gmail.com'),
        throwsArgumentError,
      );
      expect(
        () => WorkEmailVerifier.extractCorporateDomain('invalid-email'),
        throwsArgumentError,
      );
    });

    test('parses EndorsementModel and UserModel work verification fields', () {
      final endorsement = EndorsementModel.fromMap({
        'authorUid': 'u2',
        'authorName': 'Sara Lead',
        'relationship': 'Manager',
        'projectOrSkill': 'Flutter Clean Architecture',
        'comment': 'Consistently ships clean, tested production code.',
      }, id: 'end-1');

      expect(endorsement.id, 'end-1');
      expect(endorsement.relationship, 'Manager');
      expect(endorsement.projectOrSkill, 'Flutter Clean Architecture');

      final user = UserModel.fromMap({
        'uid': 'u1',
        'name': 'Mohamed Alaa',
        'email': 'm@example.com',
        'verifiedWorkDomain': 'connecthub.dev',
        'isWorkVerified': true,
      });
      expect(user.isWorkVerified, isTrue);
      expect(user.verifiedWorkDomain, 'connecthub.dev');
    });
  });
}
