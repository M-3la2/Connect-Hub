import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/features/compensation/data/models/comp_offer_model.dart';
import 'package:connecthub/features/mentorship/data/models/mentor_profile_model.dart';
import 'package:connecthub/features/testimonials/data/models/project_testimonial_model.dart';
import 'package:connecthub/web_portfolio/widgets/newsletter_and_heatmap_section.dart';

void main() {
  test('MentorProfileModel computes updated average rating accurately', () {
    const mentor = MentorProfileModel(
      uid: 'm1',
      name: 'Nadia',
      roleTitle: 'Staff Engineer',
      company: 'Stripe',
      topics: ['System Design', 'Portfolio Review'],
      averageRating: 5.0,
      reviewCount: 3,
      totalImpactMinutes: 120,
    );

    expect(mentor.nextAverageRating(3), 4.5);
    final parsed = MentorProfileModel.fromMap(mentor.toMap(), 'm1');
    expect(parsed.company, 'Stripe');
    expect(parsed.totalImpactMinutes, 120);
  });

  test('CompOfferModel calculates Year-1 TC, 4-Year Avg TC, and equity multiplier', () {
    const offer = CompOfferModel(
      label: 'Offer A',
      baseSalary: 150000,
      annualBonus: 15000,
      signOnBonus: 20000,
      fourYearEquityGrant: 200000,
      equityGrowthMultiplier: 1.5,
    );

    // Annual equity = (200k * 1.5) / 4 = 75k
    expect(offer.annualEquity, 75000);
    // Year 1 = 150k + 15k + 20k + 75k = 260k
    expect(offer.yearOneTotalComp, 260000);
    // 4-Yr Avg = 150k + 15k + 5k + 75k = 245k
    expect(offer.fourYearAvgTotalComp, 245000);
    // 4-Yr Cumulative = 600k + 60k + 20k + 300k = 980k
    expect(offer.fourYearCumulative, 980000);
  });

  test('ProjectTestimonialModel serializes and clamps rating cleanly', () {
    const t = ProjectTestimonialModel(
      id: 't1',
      clientName: 'Omar',
      clientRole: 'CTO',
      clientCompany: 'PayFlow',
      projectTitle: 'Checkout SDK',
      quote: 'Delivered two weeks early with zero regressions.',
      outcomeBadge: 'Shipped Ahead of Schedule',
      rating: 6,
    );

    final map = t.toMap();
    expect(map['rating'], 5);
    final parsed = ProjectTestimonialModel.fromMap(map, 't1');
    expect(parsed.projectTitle, 'Checkout SDK');
    expect(parsed.verified, isTrue);
  });

  test('BuilderHeatmapHelper generates 84 cells and validates emails', () {
    final cells = BuilderHeatmapHelper.generate12WeekActivity(
      projectCount: 5,
      experienceCount: 3,
      skillCount: 12,
      seedOffset: 7,
    );

    expect(cells.length, 84);
    expect(cells.every((v) => v >= 0 && v <= 4), isTrue);
    expect(BuilderHeatmapHelper.isValidEmail('founder@startup.io'), isTrue);
    expect(BuilderHeatmapHelper.isValidEmail('bad email'), isFalse);
  });
}
