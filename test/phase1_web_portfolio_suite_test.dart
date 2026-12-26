import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/features/generate_website/data/models/public_portfolio_snapshot.dart';
import 'package:connecthub/features/portfolio/data/models/certificate_model.dart';
import 'package:connecthub/features/portfolio/data/models/education_model.dart';
import 'package:connecthub/features/portfolio/data/models/experience_model.dart';
import 'package:connecthub/features/portfolio/data/models/project_model.dart';
import 'package:connecthub/features/portfolio/services/ats_resume_pdf_service.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/web_portfolio/layouts/bento_portfolio_view.dart';
import 'package:connecthub/web_portfolio/layouts/terminal_portfolio_view.dart';
import 'package:connecthub/web_portfolio/models/portfolio_analytics_models.dart';
import 'package:connecthub/web_portfolio/models/portfolio_view_data.dart';
import 'package:connecthub/web_portfolio/theme/web_portfolio_theme_preset.dart';
import 'package:connecthub/web_portfolio/widgets/hire_me_dialog.dart';

PortfolioViewData _sampleViewData({String theme = 'bento_grid'}) {
  const user = UserModel(
    uid: 'user-123',
    name: 'Mohamed Alaa',
    email: 'mohamed@example.com',
    username: 'mohamedalaa',
    headline: 'Flutter & AI Systems Engineer',
    about: 'Building cross-platform Flutter apps and FastAPI Gemini pipelines.',
    location: 'Cairo, Egypt',
    skills: ['Flutter', 'Dart', 'Firebase', 'FastAPI', 'Gemini'],
    socialLinks: SocialLinksModel(
      github: 'https://github.com/mohamedalaa',
      linkedin: 'https://linkedin.com/in/mohamedalaa',
    ),
    portfolioTheme: 'bento_grid',
    accentColorHex: '#6366F1',
  );

  final projects = [
    ProjectModel(
      id: 'p1',
      title: 'ConnectHub',
      description: 'AI-powered social network and web portfolio platform.',
      technologies: const ['Flutter', 'Firebase', 'FastAPI'],
      githubUrl: 'https://github.com/mohamedalaa/connecthub',
      isVisible: true,
    ),
  ];

  final experiences = [
    ExperienceModel(
      id: 'e1',
      company: 'Tech Labs',
      role: 'Senior Flutter Engineer',
      startDate: DateTime(2024, 1),
      isCurrent: true,
      description: 'Architected mobile and web apps for 100k+ users.',
      isVisible: true,
    ),
  ];

  final educations = [
    EducationModel(
      id: 'ed1',
      institution: 'Cairo University',
      degree: 'B.Sc.',
      fieldOfStudy: 'Computer Science',
      startDate: DateTime(2019, 9),
      endDate: DateTime(2023, 6),
      isVisible: true,
    ),
  ];

  final certificates = [
    CertificateModel(
      id: 'c1',
      title: 'Google Cloud Professional Developer',
      issuingOrganization: 'Google Cloud',
      issueDate: DateTime(2025, 4),
      isVisible: true,
    ),
  ];

  return PortfolioViewData(
    portfolioDocId: 'mohamedalaa',
    user: user,
    projects: projects,
    experiences: experiences,
    educations: educations,
    certificates: certificates,
    skills: const [
      SkillItem(name: 'Flutter', level: 0.95, category: 'Mobile & Frontend'),
      SkillItem(name: 'FastAPI', level: 0.9, category: 'Backend & Cloud'),
    ],
    stats: const [StatItem(count: 1, suffix: '+', label: 'Projects')],
    roleTitles: const ['Flutter & AI Systems Engineer'],
    portfolioTheme: theme,
    accentColorHex: '#6366F1',
  );
}

void main() {
  group('PortfolioThemePreset & WebPortfolioPalette', () {
    test('parses all supported presets and defaults unknown values to titanium', () {
      expect(PortfolioThemePreset.fromString('titanium'), PortfolioThemePreset.titanium);
      expect(PortfolioThemePreset.fromString('luxury_dark'), PortfolioThemePreset.luxuryDark);
      expect(PortfolioThemePreset.fromString('bento_grid'), PortfolioThemePreset.bentoGrid);
      expect(PortfolioThemePreset.fromString('terminal'), PortfolioThemePreset.terminal);
      expect(PortfolioThemePreset.fromString('unknown_theme'), PortfolioThemePreset.titanium);
      expect(PortfolioThemePreset.fromString(null), PortfolioThemePreset.titanium);
    });

    test('resolves custom hex accent color and falls back on malformed hex', () {
      final valid = WebPortfolioPalette.resolve(
        preset: PortfolioThemePreset.bentoGrid,
        accentColorHex: '#EC4899',
      );
      expect(valid.accent, const Color(0xFFEC4899));

      final fallback = WebPortfolioPalette.resolve(
        preset: PortfolioThemePreset.terminal,
        accentColorHex: 'not-a-hex',
      );
      expect(fallback.accent, const Color(0xFF10B981));
    });
  });

  group('PublicPortfolioSnapshot theme serialization', () {
    test('preserves docId, portfolioTheme, and accentColorHex', () {
      final snapshot = PublicPortfolioSnapshot.fromMap(
        {
          'uid': 'u1',
          'name': 'Alex Builder',
          'portfolioTheme': 'terminal',
          'accentColorHex': '#10B981',
          'publicPortfolioUrl': 'https://example.com/#/portfolio/alex',
        },
        docId: 'alex',
      );

      expect(snapshot.docId, 'alex');
      expect(snapshot.portfolioTheme, 'terminal');
      expect(snapshot.accentColorHex, '#10B981');

      final serialized = snapshot.toMap();
      expect(serialized['portfolioTheme'], 'terminal');
      expect(serialized['accentColorHex'], '#10B981');
    });
  });

  group('PortfolioAnalyticsSummary & PortfolioInquiry', () {
    test('aggregates views, 7-day views, clicks, and top projects accurately', () {
      final now = DateTime(2026, 12, 21);
      final events = [
        PortfolioAnalyticsEvent(
          id: '1',
          type: PortfolioAnalyticsEventType.pageView,
          createdAt: now.subtract(const Duration(days: 1)),
        ),
        PortfolioAnalyticsEvent(
          id: '2',
          type: PortfolioAnalyticsEventType.pageView,
          createdAt: now.subtract(const Duration(days: 12)),
        ),
        PortfolioAnalyticsEvent(
          id: '3',
          type: PortfolioAnalyticsEventType.projectClick,
          target: 'ConnectHub',
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
        PortfolioAnalyticsEvent(
          id: '4',
          type: PortfolioAnalyticsEventType.projectClick,
          target: 'ConnectHub',
          createdAt: now.subtract(const Duration(hours: 1)),
        ),
        PortfolioAnalyticsEvent(
          id: '5',
          type: PortfolioAnalyticsEventType.hireClick,
          target: 'coffee_chat',
          createdAt: now,
        ),
        PortfolioAnalyticsEvent(
          id: '6',
          type: PortfolioAnalyticsEventType.cvDownload,
          target: 'ats_pdf',
          createdAt: now,
        ),
      ];

      final summary = PortfolioAnalyticsSummary.fromEvents(events, now: now);
      expect(summary.totalViews, 2);
      expect(summary.viewsLast7Days, 1);
      expect(summary.projectClicks, 2);
      expect(summary.hireClicks, 1);
      expect(summary.cvDownloads, 1);
      expect(summary.topProjects['ConnectHub'], 2);
    });

    test('parses PortfolioInquiry fields and types', () {
      final inq = PortfolioInquiry.fromMap({
        'senderName': 'Sara Recruiter',
        'senderEmail': 'sara@startup.io',
        'inquiryType': 'coffee_chat',
        'message': 'Would love to chat about a Flutter role!',
        'status': 'new',
      }, id: 'inq-1');

      expect(inq.id, 'inq-1');
      expect(inq.inquiryType, PortfolioInquiryType.coffeeChat);
      expect(inq.isNew, isTrue);
    });
  });

  group('AtsResumePdfService', () {
    test('generates valid non-empty ATS PDF bytes', () async {
      final data = _sampleViewData();
      final bytes = await AtsResumePdfService.buildResumePdfBytes(
        user: data.user,
        projects: data.projects,
        experiences: data.experiences,
        educations: data.educations,
        certificates: data.certificates,
      );

      expect(bytes, isNotEmpty);
      final header = ascii.decode(bytes.sublist(0, 5));
      expect(header, '%PDF-');
    });
  });

  group('Web Portfolio Layouts & HireMeDialog Widgets', () {
    testWidgets('BentoPortfolioView renders identity, projects, and Hire Me CTA', (tester) async {
      final data = _sampleViewData(theme: 'bento_grid');
      final palette = WebPortfolioPalette.resolve(preset: PortfolioThemePreset.bentoGrid);
      bool hireTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BentoPortfolioView(
              data: data,
              palette: palette,
              onToggleDark: () {},
              onOpenHireMe: () => hireTapped = true,
              onDownloadAtsPdf: () {},
              onTrackProjectClick: (_) {},
              onTrackSocialClick: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Mohamed Alaa'), findsOneWidget);
      expect(find.text('ConnectHub'), findsOneWidget);
      expect(find.text('Hire Me'), findsOneWidget);

      await tester.tap(find.text('Hire Me'));
      await tester.pump();
      expect(hireTapped, isTrue);
    });

    testWidgets('TerminalPortfolioView renders terminal prompts and project listing', (tester) async {
      final data = _sampleViewData(theme: 'terminal');
      final palette = WebPortfolioPalette.resolve(preset: PortfolioThemePreset.terminal);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TerminalPortfolioView(
              data: data,
              palette: palette,
              onOpenHireMe: () {},
              onDownloadAtsPdf: () {},
              onTrackProjectClick: (_) {},
              onTrackSocialClick: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('whoami'), findsOneWidget);
      expect(find.text('Mohamed Alaa'), findsOneWidget);
      expect(find.text('ls -la projects/'), findsOneWidget);
      expect(find.text('ConnectHub'), findsOneWidget);
    });

    testWidgets('HireMeDialog validates fields and submits inquiry', (tester) async {
      final palette = WebPortfolioPalette.resolve(preset: PortfolioThemePreset.bentoGrid);
      String? submittedName;
      PortfolioInquiryType? submittedType;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HireMeDialog(
              recipientName: 'Mohamed Alaa',
              recipientEmail: 'mohamed@example.com',
              palette: palette,
              onSubmit: ({
                required String senderName,
                required String senderEmail,
                required PortfolioInquiryType inquiryType,
                required String message,
              }) async {
                submittedName = senderName;
                submittedType = inquiryType;
              },
            ),
          ),
        ),
      );

      // Submitting empty form triggers validation errors
      final initialSubmit = find.text('Send Hire / Full-Time');
      await tester.ensureVisible(initialSubmit);
      await tester.tap(initialSubmit);
      await tester.pump();
      expect(find.text('Please enter your name'), findsOneWidget);
      expect(submittedName, isNull);

      // Select Coffee Chat & fill valid data
      await tester.tap(find.text('Coffee Chat'));
      await tester.pump();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Jane Recruiter');
      await tester.enterText(fields.at(1), 'jane@acme.com');
      await tester.enterText(fields.at(2), 'Let us grab a quick virtual coffee chat!');

      final coffeeSubmit = find.text('Send Coffee Chat');
      await tester.ensureVisible(coffeeSubmit);
      await tester.tap(coffeeSubmit);
      await tester.pumpAndSettle();

      expect(submittedName, 'Jane Recruiter');
      expect(submittedType, PortfolioInquiryType.coffeeChat);
      expect(find.text('Inquiry Sent!'), findsOneWidget);
    });
  });
}
