import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connecthub/core/adapters/provider_adapters.dart';
import 'package:connecthub/core/config/portfolio_config.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/creator_economy/data/models/creator_economy_models.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Module 6: Creator Economy, Paid Tiers, Courses, Podcast + RSS, Affiliates & Community XP.
class CreatorEconomyHubView extends StatefulWidget {
  final UserModel user;

  const CreatorEconomyHubView({super.key, required this.user});

  @override
  State<CreatorEconomyHubView> createState() => _CreatorEconomyHubViewState();
}

class _CreatorEconomyHubViewState extends State<CreatorEconomyHubView> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);
  int _completedLessons = 2;
  final int _totalLessons = 6;
  int _communityXp = 340;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final episodes = [
      PodcastEpisodeModel(
        id: 'ep-01',
        title: 'Shipping Production Flutter + AI Apps',
        showNotes: 'Architecture notes on offline-first portfolios and grounded AI assistants.',
        audioUrl: '${PortfolioConfig.baseUrl}/media/ep-01.mp3',
        chapters: const ['00:00 Intro', '04:15 Architecture', '18:40 Safety & Consent'],
        publishedAt: DateTime.utc(2026, 12, 1),
      ),
    ];
    final rssXml = PodcastEpisodeModel.buildRssFeed(
      channelTitle: '${widget.user.name} Builder Podcast',
      channelLink: PortfolioConfig.baseUrl,
      channelDescription: 'Engineering & product deep dives on ConnectHub.',
      episodes: episodes,
    );
    final level = CreatorGrowthEngine.levelFromTotalXp(_communityXp);
    final sampleCommission = CreatorGrowthEngine.calculateCommission(
      grossRevenueUsd: 1200,
      commissionRatePercent: 20,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Creator Economy Hub', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Memberships'),
            Tab(text: 'Courses & Cohorts'),
            Tab(text: 'Podcast & RSS'),
            Tab(text: 'Affiliates & XP'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // Tab 1: Paid Membership Tiers
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Billing Provider: ${ProviderAdapterRegistry.payments.name} (${ProviderAdapterRegistry.payments.badgeLabel})',
                style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              _tierCard('Bronze Supporter', '\$9/mo', 'Gated community posts & templates'),
              _tierCard('Silver Builder', '\$29/mo', 'Courses, cohort discussions & monthly AMAs'),
              _tierCard('Gold Advisory', '\$99/mo', 'Priority DMs + quarterly 1:1 architecture review'),
            ],
          ),
          // Tab 2: Gated Courses & Cohort Bootcamps
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cohort Bootcamp: Full-Stack AI Systems',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: _completedLessons / _totalLessons,
                      color: kPortfolioAccent,
                      backgroundColor: AppColors.surfaceVariant,
                    ),
                    const SizedBox(height: 6),
                    Text('Progress: $_completedLessons / $_totalLessons lessons completed (drip schedule enabled)',
                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                      onPressed: () {
                        if (_completedLessons < _totalLessons) {
                          setState(() => _completedLessons++);
                        }
                      },
                      child: const Text('Mark Next Lesson Complete', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Tab 3: Native Podcast + Valid RSS 2.0 Feed
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(episodes.first.title,
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 6),
                    Text(episodes.first.showNotes, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: episodes.first.chapters
                          .map((c) => Chip(label: Text(c, style: const TextStyle(fontSize: 11))))
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: rssXml));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Valid RSS 2.0 XML feed copied to clipboard!')),
                        );
                      },
                      icon: const Icon(Icons.rss_feed_rounded, size: 17),
                      label: const Text('Copy Valid RSS 2.0 XML'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Tab 4: Affiliate Revenue-Share & Gamified Community Levels
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Affiliate & Ambassador Program',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(
                      '20% revenue share · Example \$1,200 referred sales → \$${sampleCommission.toStringAsFixed(0)} commission.',
                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 14),
                    Text('Community Level $level · $_communityXp XP',
                        style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('Anti-spam daily XP caps active. Level 3 unlocks gated job board & direct DMs.',
                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => setState(() => _communityXp += 40),
                      child: const Text('Simulate Helpful Accepted Answer (+40 XP)'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tierCard(String name, String price, String perks) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                Text(perks, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(price, style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
