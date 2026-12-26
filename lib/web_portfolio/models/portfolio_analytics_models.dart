import 'package:cloud_firestore/cloud_firestore.dart';

/// Analytics event types tracked on a public web portfolio.
class PortfolioAnalyticsEventType {
  static const String pageView = 'page_view';
  static const String projectClick = 'project_click';
  static const String hireClick = 'hire_click';
  static const String cvDownload = 'cv_download';
  static const String socialClick = 'social_click';

  static const Set<String> allowed = {
    pageView,
    projectClick,
    hireClick,
    cvDownload,
    socialClick,
  };
}

/// Single anonymous visitor interaction stored under
/// `public_portfolios/{portfolioId}/analytics_events/{eventId}`.
class PortfolioAnalyticsEvent {
  final String id;
  final String type;
  final String? target;
  final DateTime? createdAt;

  const PortfolioAnalyticsEvent({
    required this.id,
    required this.type,
    this.target,
    this.createdAt,
  });

  factory PortfolioAnalyticsEvent.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    DateTime? parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate);
    }

    return PortfolioAnalyticsEvent(
      id: id,
      type: (map['type'] as String?) ?? PortfolioAnalyticsEventType.pageView,
      target: map['target'] as String?,
      createdAt: parsedDate,
    );
  }

  factory PortfolioAnalyticsEvent.fromDoc(DocumentSnapshot doc) {
    return PortfolioAnalyticsEvent.fromMap(
      doc.data() as Map<String, dynamic>? ?? {},
      id: doc.id,
    );
  }
}

/// Aggregated portfolio visitor metrics for the mobile analytics dashboard.
class PortfolioAnalyticsSummary {
  final int totalViews;
  final int viewsLast7Days;
  final int projectClicks;
  final int hireClicks;
  final int cvDownloads;
  final int socialClicks;
  final Map<String, int> topProjects;

  const PortfolioAnalyticsSummary({
    this.totalViews = 0,
    this.viewsLast7Days = 0,
    this.projectClicks = 0,
    this.hireClicks = 0,
    this.cvDownloads = 0,
    this.socialClicks = 0,
    this.topProjects = const {},
  });

  factory PortfolioAnalyticsSummary.fromEvents(
    List<PortfolioAnalyticsEvent> events, {
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final sevenDaysAgo = referenceNow.subtract(const Duration(days: 7));

    int totalViews = 0;
    int viewsLast7Days = 0;
    int projectClicks = 0;
    int hireClicks = 0;
    int cvDownloads = 0;
    int socialClicks = 0;
    final projectCounts = <String, int>{};

    for (final event in events) {
      switch (event.type) {
        case PortfolioAnalyticsEventType.pageView:
          totalViews++;
          if (event.createdAt != null && event.createdAt!.isAfter(sevenDaysAgo)) {
            viewsLast7Days++;
          }
          break;
        case PortfolioAnalyticsEventType.projectClick:
          projectClicks++;
          final target = event.target?.trim();
          if (target != null && target.isNotEmpty) {
            projectCounts[target] = (projectCounts[target] ?? 0) + 1;
          }
          break;
        case PortfolioAnalyticsEventType.hireClick:
          hireClicks++;
          break;
        case PortfolioAnalyticsEventType.cvDownload:
          cvDownloads++;
          break;
        case PortfolioAnalyticsEventType.socialClick:
          socialClicks++;
          break;
      }
    }

    final sortedEntries = projectCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return PortfolioAnalyticsSummary(
      totalViews: totalViews,
      viewsLast7Days: viewsLast7Days,
      projectClicks: projectClicks,
      hireClicks: hireClicks,
      cvDownloads: cvDownloads,
      socialClicks: socialClicks,
      topProjects: Map.fromEntries(sortedEntries.take(5)),
    );
  }
}

/// Supported "Hire Me / Coffee Chat" inquiry types.
enum PortfolioInquiryType {
  hire('hire', 'Hire / Full-Time'),
  freelance('freelance', 'Freelance Project'),
  coffeeChat('coffee_chat', 'Coffee Chat'),
  collaboration('collaboration', 'Collaboration');

  final String id;
  final String label;

  const PortfolioInquiryType(this.id, this.label);

  static PortfolioInquiryType fromString(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final item in PortfolioInquiryType.values) {
      if (item.id == normalized) return item;
    }
    return PortfolioInquiryType.hire;
  }
}

/// Public visitor inquiry stored under
/// `public_portfolios/{portfolioId}/inquiries/{inquiryId}`.
class PortfolioInquiry {
  final String id;
  final String senderName;
  final String senderEmail;
  final PortfolioInquiryType inquiryType;
  final String message;
  final String status; // 'new' | 'read' | 'replied'
  final DateTime? createdAt;

  const PortfolioInquiry({
    required this.id,
    required this.senderName,
    required this.senderEmail,
    required this.inquiryType,
    required this.message,
    this.status = 'new',
    this.createdAt,
  });

  bool get isNew => status == 'new';

  factory PortfolioInquiry.fromMap(Map<String, dynamic> map, {String id = ''}) {
    final rawDate = map['createdAt'];
    DateTime? parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate);
    }

    return PortfolioInquiry(
      id: id,
      senderName: (map['senderName'] as String?) ?? 'Visitor',
      senderEmail: (map['senderEmail'] as String?) ?? '',
      inquiryType: PortfolioInquiryType.fromString(map['inquiryType'] as String?),
      message: (map['message'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'new',
      createdAt: parsedDate,
    );
  }

  factory PortfolioInquiry.fromDoc(DocumentSnapshot doc) {
    return PortfolioInquiry.fromMap(
      doc.data() as Map<String, dynamic>? ?? {},
      id: doc.id,
    );
  }
}
