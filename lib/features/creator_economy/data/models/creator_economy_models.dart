import 'package:cloud_firestore/cloud_firestore.dart';

/// Module 6: Configurable Paid Membership Tier (Bronze / Silver / Gold).
class MembershipTierModel {
  final String id;
  final String name;
  final double monthlyPriceUsd;
  final List<String> perks;

  const MembershipTierModel({
    required this.id,
    required this.name,
    required this.monthlyPriceUsd,
    required this.perks,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'monthlyPriceUsd': monthlyPriceUsd,
        'perks': perks,
        'updatedAt': FieldValue.serverTimestamp(),
      };
}

/// Podcast Episode with timestamped chapters and valid RSS 2.0 XML builder.
class PodcastEpisodeModel {
  final String id;
  final String title;
  final String showNotes;
  final String audioUrl;
  final List<String> chapters;
  final DateTime publishedAt;

  const PodcastEpisodeModel({
    required this.id,
    required this.title,
    required this.showNotes,
    required this.audioUrl,
    this.chapters = const [],
    required this.publishedAt,
  });

  static String escapeXml(String input) => input
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&apos;');

  static String buildRssFeed({
    required String channelTitle,
    required String channelLink,
    required String channelDescription,
    required List<PodcastEpisodeModel> episodes,
  }) {
    final itemsXml = episodes.map((ep) {
      final desc = [ep.showNotes, if (ep.chapters.isNotEmpty) 'Chapters: ${ep.chapters.join(' | ')}'].join('\n');
      return '''
    <item>
      <title>${escapeXml(ep.title)}</title>
      <description>${escapeXml(desc)}</description>
      <enclosure url="${escapeXml(ep.audioUrl)}" type="audio/mpeg" length="0" />
      <guid isPermaLink="false">${escapeXml(ep.id)}</guid>
      <pubDate>${ep.publishedAt.toUtc().toIso8601String()}</pubDate>
    </item>''';
    }).join('\n');

    return '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0">
  <channel>
    <title>${escapeXml(channelTitle)}</title>
    <link>${escapeXml(channelLink)}</link>
    <description>${escapeXml(channelDescription)}</description>
$itemsXml
  </channel>
</rss>''';
  }
}

/// Affiliate & Ambassador Revenue-Share Calculator + Anti-Spam Community XP Engine.
class CreatorGrowthEngine {
  static double calculateCommission({
    required double grossRevenueUsd,
    required double commissionRatePercent,
  }) {
    final rate = commissionRatePercent.clamp(0, 50);
    return double.parse((grossRevenueUsd * (rate / 100.0)).toStringAsFixed(2));
  }

  /// Anti-spam XP calculator: caps daily post/comment XP to discourage low-signal flooding.
  static int calculateXp({
    required int helpfulPostsToday,
    required int helpfulCommentsToday,
    required int acceptedAnswersToday,
  }) {
    final cappedPosts = helpfulPostsToday.clamp(0, 3);
    final cappedComments = helpfulCommentsToday.clamp(0, 10);
    final cappedAccepted = acceptedAnswersToday.clamp(0, 5);
    return (cappedPosts * 25) + (cappedComments * 5) + (cappedAccepted * 40);
  }

  static int levelFromTotalXp(int totalXp) {
    if (totalXp < 100) return 1;
    if (totalXp < 300) return 2;
    if (totalXp < 700) return 3;
    if (totalXp < 1500) return 4;
    return 5;
  }
}
