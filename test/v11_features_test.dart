import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/features/credentials/data/models/credential_wallet_item.dart';
import 'package:connecthub/features/estimator/data/models/scope_estimate_model.dart';
import 'package:connecthub/features/priority_dm/data/models/priority_dm_model.dart';
import 'package:connecthub/features/scheduling/data/models/booking_event_type_model.dart';

void main() {
  test('BookingEventTypeModel slugifies titles, formats price, and builds booking URL', () {
    final slug = BookingEventTypeModel.slugify('30m Architecture Discovery!');
    expect(slug, '30m-architecture-discovery');

    const freeEvent = BookingEventTypeModel(id: 'e1', slug: 'intro', title: 'Intro', priceUsd: 0);
    const paidEvent = BookingEventTypeModel(id: 'e2', slug: 'consult', title: 'Consult', priceUsd: 120);
    expect(freeEvent.formattedPrice, 'Free');
    expect(paidEvent.formattedPrice, '\$120');
    expect(
      paidEvent.bookingUrl('https://connecthub-hub-2026.web.app', 'mohamed'),
      'https://connecthub-hub-2026.web.app/u/mohamed/book/consult',
    );
  });

  test('CredentialWalletItem generates deterministic OB3 verification code and checks expiry', () {
    final code1 = CredentialWalletItem.buildVerificationCode(
      uid: 'u1',
      title: 'AWS Solutions Architect',
      issuer: 'Amazon',
    );
    final code2 = CredentialWalletItem.buildVerificationCode(
      uid: 'u1',
      title: 'AWS Solutions Architect',
      issuer: 'Amazon',
    );
    expect(code1, code2);
    expect(code1.startsWith('CH-OB3-'), isTrue);

    final activeItem = CredentialWalletItem(
      id: 'c1',
      title: 'AWS',
      issuer: 'Amazon',
      category: 'Certificate',
      verificationCode: code1,
      issuedAt: DateTime(2025, 1, 1),
      expiresAt: DateTime(2028, 1, 1),
    );
    expect(activeItem.isActiveAt(DateTime(2026, 6, 1)), isTrue);
    expect(activeItem.isActiveAt(DateTime(2029, 1, 1)), isFalse);
  });

  test('PriorityDmModel serializes and tracks answered state', () {
    const dm = PriorityDmModel(
      id: 'dm1',
      senderUid: 'u2',
      senderName: 'Sara',
      category: 'Resume Review',
      question: 'Can you review my Flutter resume?',
      offerUsd: 25,
      status: 'answered',
      replyText: 'Great impact metrics — tighten the summary.',
    );

    expect(dm.isAnswered, isTrue);
    final parsed = PriorityDmModel.fromMap(dm.toMap(), 'dm1');
    expect(parsed.category, 'Resume Review');
    expect(parsed.offerUsd, 25);
  });

  test('ScopeEstimatorEngine computes price range, timeline, and rush surcharge', () {
    final standard = ScopeEstimatorEngine.calculate(
      projectType: 'Mobile App (Flutter)',
      complexity: 'Standard',
      selectedAddons: [ScopeEstimatorEngine.defaultAddons.first],
      rushDelivery: false,
    );
    final rush = ScopeEstimatorEngine.calculate(
      projectType: 'Mobile App (Flutter)',
      complexity: 'Standard',
      selectedAddons: [ScopeEstimatorEngine.defaultAddons.first],
      rushDelivery: true,
    );

    expect(standard.minPriceUsd, greaterThan(0));
    expect(standard.maxPriceUsd, greaterThan(standard.minPriceUsd));
    expect(rush.maxPriceUsd, greaterThan(standard.maxPriceUsd));
    expect(rush.minWeeks, lessThanOrEqualTo(standard.minWeeks));
  });
}
