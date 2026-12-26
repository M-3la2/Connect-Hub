import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/portfolio_analytics_models.dart';

/// Handles public visitor analytics tracking, "Hire Me / Coffee Chat"
/// inquiry submission, and owner-side dashboard reads for `public_portfolios`.
class WebPortfolioEngagementService {
  final FirebaseFirestore _firestore;
  final Set<String> _trackedViewsInSession = <String>{};

  WebPortfolioEngagementService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Fire-and-forget visitor event logger. Never throws so portfolio UX is never blocked.
  Future<void> trackEvent({
    required String? portfolioDocId,
    required String type,
    String? target,
  }) async {
    final docId = portfolioDocId?.trim();
    if (docId == null || docId.isEmpty) return;
    if (!PortfolioAnalyticsEventType.allowed.contains(type)) return;

    if (type == PortfolioAnalyticsEventType.pageView) {
      if (_trackedViewsInSession.contains(docId)) return;
      _trackedViewsInSession.add(docId);
    }

    final trimmedTarget = target?.trim();
    final safeTarget = (trimmedTarget != null && trimmedTarget.isNotEmpty)
        ? (trimmedTarget.length > 120
            ? trimmedTarget.substring(0, 120)
            : trimmedTarget)
        : null;

    try {
      await _firestore
          .collection('public_portfolios')
          .doc(docId)
          .collection('analytics_events')
          .add({
        'type': type,
        'target': safeTarget,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[WebPortfolioEngagement] Failed to track $type: $e');
    }
  }

  /// Submits a validated "Hire Me / Coffee Chat" inquiry from a public web visitor.
  Future<void> submitInquiry({
    required String portfolioDocId,
    required String senderName,
    required String senderEmail,
    required PortfolioInquiryType inquiryType,
    required String message,
  }) async {
    final docId = portfolioDocId.trim();
    if (docId.isEmpty) {
      throw ArgumentError('Portfolio document ID is required.');
    }

    final cleanName = senderName.trim();
    final cleanEmail = senderEmail.trim();
    final cleanMessage = message.trim();

    if (cleanName.isEmpty || cleanName.length > 100) {
      throw ArgumentError('Please enter your name (1-100 characters).');
    }
    if (cleanEmail.length < 3 || !cleanEmail.contains('@') || cleanEmail.length > 150) {
      throw ArgumentError('Please enter a valid email address.');
    }
    if (cleanMessage.length < 5 || cleanMessage.length > 1500) {
      throw ArgumentError('Please enter a message (5-1500 characters).');
    }

    await _firestore
        .collection('public_portfolios')
        .doc(docId)
        .collection('inquiries')
        .add({
      'senderName': cleanName,
      'senderEmail': cleanEmail,
      'inquiryType': inquiryType.id,
      'message': cleanMessage,
      'status': 'new',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Also record a hire_click event silently.
    await trackEvent(
      portfolioDocId: docId,
      type: PortfolioAnalyticsEventType.hireClick,
      target: inquiryType.id,
    );
  }

  /// Resolves the Firestore document ID of the owner's published portfolio.
  Future<String?> resolveOwnerPortfolioDocId(String uid) async {
    if (uid.trim().isEmpty) return null;
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      final explicitId = (userDoc.data()?['publicPortfolioDocId'] as String?)?.trim();
      if (explicitId != null && explicitId.isNotEmpty) {
        return explicitId;
      }

      final query = await _firestore
          .collection('public_portfolios')
          .where('uid', isEqualTo: uid)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        return query.docs.first.id;
      }
    } catch (e) {
      debugPrint('[WebPortfolioEngagement] Failed to resolve portfolio docId: $e');
    }
    return null;
  }

  /// Fetches and aggregates the latest 200 analytics events for the portfolio owner.
  Future<PortfolioAnalyticsSummary> fetchAnalyticsSummary(String portfolioDocId) async {
    final snap = await _firestore
        .collection('public_portfolios')
        .doc(portfolioDocId)
        .collection('analytics_events')
        .orderBy('createdAt', descending: true)
        .limit(200)
        .get();

    final events = snap.docs.map(PortfolioAnalyticsEvent.fromDoc).toList();
    return PortfolioAnalyticsSummary.fromEvents(events);
  }

  /// Fetches incoming "Hire Me / Coffee Chat" inquiries for the portfolio owner.
  Future<List<PortfolioInquiry>> fetchInquiries(String portfolioDocId) async {
    final snap = await _firestore
        .collection('public_portfolios')
        .doc(portfolioDocId)
        .collection('inquiries')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .get();

    return snap.docs.map(PortfolioInquiry.fromDoc).toList();
  }

  /// Updates an inquiry status (`new`, `read`, `replied`).
  Future<void> updateInquiryStatus({
    required String portfolioDocId,
    required String inquiryId,
    required String status,
  }) async {
    await _firestore
        .collection('public_portfolios')
        .doc(portfolioDocId)
        .collection('inquiries')
        .doc(inquiryId)
        .update({'status': status});
  }
}
