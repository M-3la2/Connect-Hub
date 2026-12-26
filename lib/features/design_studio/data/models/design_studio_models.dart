import 'package:cloud_firestore/cloud_firestore.dart';

/// Module 3: Custom Domain (CNAME) & SSL Verification status.
/// Never reports connected before actual DNS verification succeeds.
class CustomDomainConfig {
  final String domain;
  final String expectedCnameTarget;
  final String verificationStatus; // pending_dns | verified | error
  final String sslStatus; // pending | active

  const CustomDomainConfig({
    required this.domain,
    this.expectedCnameTarget = 'connecthub-hub-2026.web.app',
    this.verificationStatus = 'pending_dns',
    this.sslStatus = 'pending',
  });

  bool get isVerified => verificationStatus == 'verified' && sslStatus == 'active';

  static bool isValidDomainSyntax(String input) {
    final cleaned = input.trim().toLowerCase();
    return RegExp(r'^[a-z0-9-]+(\.[a-z0-9-]+)+$').hasMatch(cleaned);
  }

  Map<String, dynamic> toMap() => {
        'domain': domain,
        'expectedCnameTarget': expectedCnameTarget,
        'verificationStatus': verificationStatus,
        'sslStatus': sslStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}

/// Spatial Design Critique Pin placed at normalized (x, y) coordinates on a mockup.
class CritiquePinModel {
  final String id;
  final int pinNumber;
  final double x; // 0.0 - 1.0
  final double y; // 0.0 - 1.0
  final String authorName;
  final String comment;
  final bool resolved;

  const CritiquePinModel({
    required this.id,
    required this.pinNumber,
    required this.x,
    required this.y,
    required this.authorName,
    required this.comment,
    this.resolved = false,
  });

  Map<String, dynamic> toMap() => {
        'pinNumber': pinNumber,
        'x': x.clamp(0.0, 1.0),
        'y': y.clamp(0.0, 1.0),
        'authorName': authorName,
        'comment': comment,
        'resolved': resolved,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// Privacy-safe Portfolio A/B Test experiment model.
class PortfolioAbTestModel {
  final String variantAHeadline;
  final String variantBHeadline;
  final int viewsA;
  final int clicksA;
  final int viewsB;
  final int clicksB;

  const PortfolioAbTestModel({
    required this.variantAHeadline,
    required this.variantBHeadline,
    required this.viewsA,
    required this.clicksA,
    required this.viewsB,
    required this.clicksB,
  });

  double get ctrA => viewsA <= 0 ? 0 : (clicksA / viewsA) * 100.0;
  double get ctrB => viewsB <= 0 ? 0 : (clicksB / viewsB) * 100.0;
  bool get hasMinimumSampleSize => (viewsA + viewsB) >= 100;
}
