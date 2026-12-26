import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/core/adapters/provider_adapters.dart';
import 'package:connecthub/core/security/consent_and_audit_service.dart';
import 'package:connecthub/core/services/demo_data_seeder_service.dart';
import 'package:connecthub/web_portfolio/pages/connecthub_landing_page.dart';
import 'package:connecthub/features/ats_suite/data/models/ats_suite_models.dart';
import 'package:connecthub/features/creator_economy/data/models/creator_economy_models.dart';
import 'package:connecthub/features/design_studio/data/models/design_studio_models.dart';
import 'package:connecthub/features/dev_proof/data/models/dev_proof_models.dart';
import 'package:connecthub/features/freelance_ops/data/models/freelance_ops_models.dart';
import 'package:connecthub/features/mobile_ai/data/models/mobile_ai_models.dart';
import 'package:connecthub/features/social_suite/data/models/social_suite_models.dart';

void main() {
  test('ProviderAdapterRegistry honestly reports Test Mode when env vars are unset', () {
    expect(ProviderAdapterRegistry.all.length, 6);
    expect(ProviderAdapterRegistry.payments.badgeLabel, 'Test Mode');
    expect(ProviderAdapterRegistry.eSign.badgeLabel, 'Test Mode');
    final exportJson = ConsentAndAuditService.buildPortableExportJson(
      uid: 'u1',
      name: 'Ada',
      email: 'ada@example.com',
      profileData: {'headline': 'Staff Engineer'},
    );
    expect(exportJson.contains('"platform": "ConnectHub"'), isTrue);
  });

  test('Module 1: InMail credit refund window & Weighted Endorsement calculator', () {
    final sent = DateTime.utc(2026, 12, 1, 10, 0);
    final msg = InMailCreditMessage(
      id: 'm1',
      senderUid: 'u1',
      recipientName: 'Nadia',
      subject: 'Staff Role Intro',
      body: 'Would love to connect.',
      guaranteedResponseHours: 72,
      responded: false,
      sentAt: sent,
    );
    expect(msg.isRefundEligibleAt(sent.add(const Duration(hours: 24))), isFalse);
    expect(msg.isRefundEligibleAt(sent.add(const Duration(hours: 73))), isTrue);

    expect(
      WeightedEndorsementCalculator.computeWeight(seniority: 'Staff', verifiedDomain: true),
      2.5,
    );
  });

  test('Module 2: Tech Q&A staleness detection and Contest Elo calculation', () {
    final oldQuestion = TechQuestionModel(
      id: 'q1',
      authorUid: 'u1',
      authorName: 'Omar',
      title: 'Flutter Web WASM routing',
      body: 'Details...',
      updatedAt: DateTime.utc(2025, 1, 1),
    );
    expect(oldQuestion.isStaleAt(DateTime.utc(2026, 12, 1)), isTrue);

    final nextElo = ContestEloCalculator.updatedRating(
      currentRating: 1500,
      opponentAvgRating: 1600,
      actualScore: 1.0,
    );
    expect(nextElo, greaterThan(1500));
  });

  test('Module 3: Custom domain validation & Portfolio A/B CTR math', () {
    expect(CustomDomainConfig.isValidDomainSyntax('portfolio.builder.dev'), isTrue);
    expect(CustomDomainConfig.isValidDomainSyntax('not a domain'), isFalse);

    const cfg = CustomDomainConfig(domain: 'portfolio.builder.dev');
    expect(cfg.isVerified, isFalse);

    const ab = PortfolioAbTestModel(
      variantAHeadline: 'A',
      variantBHeadline: 'B',
      viewsA: 50,
      clicksA: 5,
      viewsB: 50,
      clicksB: 10,
    );
    expect(ab.ctrA, 10.0);
    expect(ab.ctrB, 20.0);
    expect(ab.hasMinimumSampleSize, isTrue);
  });

  test('Module 4 & 5: Milestone state transitions, timesheet billing & ATS human-review guard', () {
    const ms = MilestonePaymentModel(
      id: 'ms1',
      contractTitle: 'App MVP',
      milestoneName: 'Phase 1',
      amountUsd: 1500,
      status: 'draft',
    );
    expect(ms.nextStatus, 'funded_test');

    const ts = TimesheetEntryModel(id: 't1', projectTitle: 'Audit', hours: 4.5, hourlyRateUsd: 100);
    expect(ts.billableTotal, 450.0);

    const candidate = AtsCandidateRecord(
      id: 'c1',
      candidateName: 'Sam',
      roleTitle: 'Engineer',
      stage: 'Screening',
      hasIntegrityFlag: true,
      integrityEvidence: 'Duplicate submission timestamp',
    );
    expect(candidate.allowsAutoReject, isFalse);
    expect(candidate.nextStage, 'Take-Home');
  });

  test('Module 6 & 7: Valid RSS 2.0 XML, anti-spam XP caps, OCR parsing & original-preserving translation', () {
    final xml = PodcastEpisodeModel.buildRssFeed(
      channelTitle: 'Builder & AI',
      channelLink: 'https://connecthub-hub-2026.web.app',
      channelDescription: 'Tech talks',
      episodes: [
        PodcastEpisodeModel(
          id: 'ep1',
          title: 'Episode 1',
          showNotes: 'Notes',
          audioUrl: 'https://example.com/1.mp3',
          publishedAt: DateTime.utc(2026, 12, 1),
        ),
      ],
    );
    expect(xml.contains('<rss version="2.0">'), isTrue);
    expect(xml.contains('Builder &amp; AI'), isTrue);

    expect(
      CreatorGrowthEngine.calculateCommission(grossRevenueUsd: 1000, commissionRatePercent: 20),
      200.0,
    );
    // Anti-spam daily cap: 99 posts still capped at 3 * 25 = 75 XP
    expect(
      CreatorGrowthEngine.calculateXp(helpfulPostsToday: 99, helpfulCommentsToday: 0, acceptedAnswersToday: 0),
      75,
    );

    final card = ParsedBusinessCard.parseRawOcrText('Tariq Hassan\nAcme Labs\ntariq@acme.io');
    expect(card.name, 'Tariq Hassan');
    expect(card.company, 'Acme Labs');
    expect(card.email, 'tariq@acme.io');

    final tr = InlineTranslationResult.translatePreview(text: 'Hello team', targetLanguage: 'ar');
    expect(tr.originalText, 'Hello team');
    expect(tr.translatedText.contains('[AR Translation]'), isTrue);
  });

  test('DemoDataSeederService builds strictly fictional idempotent payloads', () {
    final payloads = DemoDataSeederService.buildFictionalPayloads(
      ownerUid: 'u-demo',
      ownerName: 'Demo Builder',
    );
    expect(payloads.length, 5);
    expect(payloads.values.every((p) => p['isFictionalDemo'] == true), isTrue);
    expect(payloads.keys.contains('company_pages/demo_novacloud'), isTrue);
  });

  testWidgets('ConnectHubLandingPage renders hero handle-claim, guest shortlist, and README badge', (tester) async {
    final md = PortfolioEmbedBadgeBuilder.buildMarkdownBadge('mohamed');
    expect(md.contains('ConnectHub-Verified_Portfolio'), isTrue);
    expect(md.contains('/#/portfolio/mohamed'), isTrue);

    await tester.pumpWidget(const MaterialApp(home: ConnectHubLandingPage()));
    expect(find.text('ConnectHub'), findsOneWidget);
    expect(find.text('Saved (0)'), findsOneWidget);
    expect(find.text('Claim / Open Handle'), findsOneWidget);

    // Scroll to and tap a bookmark icon to save a demo builder into guest shortlist
    final bookmarkBtn = find.byIcon(Icons.bookmark_border).last;
    await tester.ensureVisible(bookmarkBtn);
    await tester.pumpAndSettle();
    await tester.tap(bookmarkBtn);
    await tester.pumpAndSettle();
    expect(find.text('Saved (1)'), findsOneWidget);
  });
}
