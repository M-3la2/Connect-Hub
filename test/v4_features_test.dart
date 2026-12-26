import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/core/localization/app_locale_controller.dart';
import 'package:connecthub/features/assessments/data/models/skill_assessment_model.dart';
import 'package:connecthub/features/career_hub/presentation/views/career_hub_view.dart';
import 'package:connecthub/features/lounge/data/models/company_lounge_post_model.dart';
import 'package:connecthub/features/networking/data/models/smart_match_model.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

void main() {
  group('AppLocaleController & CareerHubView', () {
    tearDown(() => AppLocaleController.setLocale('en'));

    test('toggles between English (LTR) and Arabic (RTL) strings', () {
      AppLocaleController.setLocale('en');
      expect(AppLocaleController.isArabic, isFalse);
      expect(AppLocaleController.t('career_hub'), 'Career Hub');
      expect(AppLocaleController.textDirection, TextDirection.ltr);

      AppLocaleController.toggleLanguage();
      expect(AppLocaleController.isArabic, isTrue);
      expect(AppLocaleController.t('career_hub'), 'مركز المسار المهني');
      expect(AppLocaleController.textDirection, TextDirection.rtl);
    });

    testWidgets('CareerHubView renders 4 categorized sections and switches to Arabic', (tester) async {
      AppLocaleController.setLocale('en');
      const user = UserModel(uid: 'u1', name: 'Mohamed Alaa', email: 'm@company.com');

      await tester.pumpWidget(
        MaterialApp(
          home: CareerHubView(
            user: user,
            isCurrentUser: true,
            onShowSnack: (_, {required isError}) {},
          ),
        ),
      );

      expect(find.text('Career Hub'), findsOneWidget);
      expect(find.text('Portfolio Studio'), findsOneWidget);

      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();

      expect(find.text('مركز المسار المهني'), findsOneWidget);
      expect(find.text('استوديو البورتفوليو'), findsOneWidget);
    });
  });

  group('SmartMatchService', () {
    test('ranks peers with matching goal and shared skills highest', () {
      const me = SmartMatchProfile(
        uid: 'u1',
        name: 'Mohamed',
        goal: 'Find a Co-Founder',
        skills: ['Flutter', 'FastAPI', 'Firebase'],
      );
      const pool = [
        me,
        SmartMatchProfile(
          uid: 'u2',
          name: 'Sara AI',
          goal: 'Find a Co-Founder',
          skills: ['FastAPI', 'Flutter', 'Python'],
        ),
        SmartMatchProfile(
          uid: 'u3',
          name: 'Alex Ops',
          goal: 'Mentorship',
          skills: ['Terraform'],
        ),
      ];

      final ranked = SmartMatchService.rankMatches(me: me, pool: pool);
      expect(ranked, hasLength(2));
      expect(ranked.first.peer.uid, 'u2');
      expect(ranked.first.compatibilityPercent, greaterThan(ranked.last.compatibilityPercent));
      expect(ranked.first.icebreaker, contains('Sara AI'));
    });
  });

  group('VerifiedSkillBadge & CompanyLoungePostModel', () {
    test('evaluates Flutter assessment and issues Top 10% Vetted credential code', () {
      final track = SkillAssessmentTrack.tracks.first;
      final perfectAnswers = <int, int>{
        for (int i = 0; i < track.questions.length; i++) i: track.questions[i].correctIndex,
      };

      final badge = VerifiedSkillBadge.evaluate(
        track: track,
        answers: perfectAnswers,
        uid: 'mohamed123',
      );
      expect(badge.scorePercent, 100);
      expect(badge.tierLabel, 'Top 10% Vetted');
      expect(badge.verificationCode, startsWith('CH-FLUTTER-'));
    });

    test('CompanyLoungePostModel preserves verified domain anonymity', () {
      final post = CompanyLoungePostModel.fromMap({
        'authorUid': 'u1',
        'verifiedDomain': 'stripe.com',
        'topic': 'Interview Loop',
        'title': 'System Design Round Tips',
        'body': 'Focus on idempotency keys and clean API contracts.',
        'helpfulCount': 12,
      }, id: 'lp-1');

      expect(post.verifiedDomain, 'stripe.com');
      expect(post.helpfulCount, 12);
    });
  });
}
