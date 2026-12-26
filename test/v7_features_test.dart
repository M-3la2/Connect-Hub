import 'package:flutter_test/flutter_test.dart';
import 'package:connecthub/core/services/connecthub_ai_client.dart';
import 'package:connecthub/features/referrals/data/models/referral_offer_model.dart';
import 'package:connecthub/features/storefront/data/models/digital_product_model.dart';

void main() {
  group('ReferralOfferModel & DigitalProductModel', () {
    test('ReferralOfferModel tracks requester UIDs cleanly', () {
      final offer = ReferralOfferModel.fromMap({
        'insiderUid': 'in1',
        'insiderName': 'Sara Insider',
        'companyDomain': 'google.com',
        'rolesAccepting': 'Flutter & AI Engineers',
        'notes': 'Send verified portfolio',
        'requesterUids': ['u1'],
      }, id: 'ref-1');

      expect(offer.companyDomain, 'google.com');
      expect(offer.hasRequested('u1'), isTrue);
      expect(offer.hasRequested('u9'), isFalse);
    });

    test('DigitalProductModel formats free and paid prices', () {
      const freeProd = DigitalProductModel(
        id: 'p1',
        title: 'Starter Kit',
        description: 'Free template',
        priceUsd: 0,
        checkoutUrl: 'https://example.com',
      );
      const paidProd = DigitalProductModel(
        id: 'p2',
        title: 'Flutter Pro UI Kit',
        description: '50 screens',
        priceUsd: 29,
        checkoutUrl: 'https://gumroad.com/l/flutter-pro',
      );

      expect(freeProd.formattedPrice, 'Free');
      expect(paidProd.formattedPrice, '\$29');
    });
  });

  group('ConnectHubAiClient Cold Outreach Sequence Fallback', () {
    test('generates 3 personalized outreach steps', () {
      final steps = ConnectHubAiClient.localOutreachSequence(
        recipientName: 'Alex',
        company: 'Stripe',
        targetRole: 'Senior Flutter Engineer',
        senderName: 'Mohamed Alaa',
      );

      expect(steps, hasLength(3));
      expect(steps.first.subject, contains('Stripe'));
      expect(steps.first.message, contains('Alex'));
      expect(steps.first.message, contains('Mohamed Alaa'));
    });
  });
}
