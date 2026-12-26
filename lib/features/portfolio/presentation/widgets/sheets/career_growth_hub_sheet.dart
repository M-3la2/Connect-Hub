import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connecthub/core/services/connecthub_ai_client.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/portfolio/services/builder_reputation_service.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// 3-Tab Career Growth Hub:
/// 1. Builder Reputation Score & Shipping Streak
/// 2. Salary & Offer Negotiation Coach
/// 3. 12-Week Interactive Career Roadmap
Future<void> showCareerGrowthHubSheet({
  required BuildContext context,
  required UserModel user,
  required Function(String, {required bool isError}) onShowSnack,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.86,
      child: _CareerGrowthHubBody(user: user, onShowSnack: onShowSnack),
    ),
  );
}

class _CareerGrowthHubBody extends StatefulWidget {
  final UserModel user;
  final Function(String, {required bool isError}) onShowSnack;

  const _CareerGrowthHubBody({required this.user, required this.onShowSnack});

  @override
  State<_CareerGrowthHubBody> createState() => _CareerGrowthHubBodyState();
}

class _CareerGrowthHubBodyState extends State<_CareerGrowthHubBody>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _aiClient = ConnectHubAiClient();

  BuilderReputation? _reputation;
  bool _loadingRep = true;

  // Salary coach
  final _roleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController(text: 'Remote');
  final _baseCtrl = TextEditingController(text: '110000');
  final _yearsCtrl = TextEditingController(text: '3');
  bool _negotiating = false;
  SalaryNegotiationPlan? _salaryPlan;

  // Roadmap
  final _dreamRoleCtrl = TextEditingController(text: 'Staff Flutter & AI Architect');
  bool _generatingRoadmap = false;
  List<CareerMilestoneItem> _milestones = const [];
  final Set<int> _completedMilestones = <int>{};

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _roleCtrl.text = widget.user.headline?.trim().isNotEmpty == true
        ? widget.user.headline!.trim()
        : 'Software Engineer';
    _loadReputation();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _roleCtrl.dispose();
    _locationCtrl.dispose();
    _baseCtrl.dispose();
    _yearsCtrl.dispose();
    _dreamRoleCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadReputation() async {
    try {
      final db = FirebaseFirestore.instance;
      final snaps = await Future.wait([
        db.collection('users').doc(widget.user.uid).collection('projects').get(),
        db.collection('users').doc(widget.user.uid).collection('experience').get(),
        db.collection('users').doc(widget.user.uid).collection('articles').get(),
        db.collection('users').doc(widget.user.uid).collection('endorsements').get(),
      ]);
      final rep = BuilderReputationService.calculate(
        user: widget.user,
        projectsCount: snaps[0].docs.length,
        experiencesCount: snaps[1].docs.length,
        articlesCount: snaps[2].docs.length,
        endorsementsCount: snaps[3].docs.length,
      );
      if (mounted) {
        setState(() {
          _reputation = rep;
          _loadingRep = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _reputation = BuilderReputationService.calculate(
            user: widget.user,
            projectsCount: 0,
            experiencesCount: 0,
            articlesCount: 0,
            endorsementsCount: 0,
          );
          _loadingRep = false;
        });
      }
    }
  }

  Future<void> _runSalaryCoach() async {
    final base = int.tryParse(_baseCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 100000;
    final years = int.tryParse(_yearsCtrl.text.trim()) ?? 2;
    setState(() => _negotiating = true);
    final plan = await _aiClient.negotiateSalary(
      role: _roleCtrl.text.trim(),
      location: _locationCtrl.text.trim(),
      offeredBaseUsd: base,
      yearsExperience: years,
    );
    if (mounted) {
      setState(() {
        _salaryPlan = plan;
        _negotiating = false;
      });
    }
  }

  Future<void> _runRoadmap() async {
    if (_dreamRoleCtrl.text.trim().isEmpty) return;
    setState(() {
      _generatingRoadmap = true;
      _completedMilestones.clear();
    });
    final items = await _aiClient.generateCareerRoadmap(
      dreamRole: _dreamRoleCtrl.text.trim(),
      portfolioSnapshot: {
        'name': widget.user.name,
        'headline': widget.user.headline,
        'skills': widget.user.skills,
      },
    );
    if (mounted) {
      setState(() {
        _milestones = items;
        _generatingRoadmap = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.glassBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Career Growth Hub',
              style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            TabBar(
              controller: _tabs,
              indicatorColor: kPortfolioAccent,
              labelColor: kPortfolioAccent,
              unselectedLabelColor: kPortfolioTextMuted,
              tabs: const [
                Tab(text: 'Score'),
                Tab(text: 'Salary'),
                Tab(text: 'Roadmap'),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _buildScoreTab(),
                  _buildSalaryTab(),
                  _buildRoadmapTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreTab() {
    if (_loadingRep || _reputation == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final rep = _reputation!;
    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: kPortfolioAccent.withValues(alpha: 0.16),
                child: Text(
                  '${rep.score}',
                  style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 20),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(rep.tier, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      'Shipping Streak: ${rep.streakWeeks} week(s)',
                      style: const TextStyle(color: Color(0xFFF97316), fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Earned Builder Badges', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        if (rep.earnedBadges.isEmpty)
          Text(
            'Publish your web portfolio, add projects, verify your work email, or publish an article to earn badges!',
            style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: rep.earnedBadges
                .map((b) => Chip(
                      avatar: Icon(Icons.verified_rounded, size: 16, color: kPortfolioAccent),
                      label: Text(b),
                      backgroundColor: AppColors.card,
                    ))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildSalaryTab() {
    return ListView(
      children: [
        TextField(controller: _roleCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Role')),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: TextField(controller: _baseCtrl, keyboardType: TextInputType.number, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Offered Base (USD)'))),
            const SizedBox(width: 8),
            Expanded(child: TextField(controller: _yearsCtrl, keyboardType: TextInputType.number, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Years Exp'))),
          ],
        ),
        const SizedBox(height: 8),
        TextField(controller: _locationCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Location')),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPortfolioAccent,
            foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _negotiating ? null : _runSalaryCoach,
          icon: const Icon(Icons.attach_money_rounded),
          label: Text(_negotiating ? 'Analyzing Offer...' : 'Generate Negotiation Strategy', style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
        if (_salaryPlan != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Suggested Counter: \$${_salaryPlan!.suggestedCounterBaseUsd}',
                  style: const TextStyle(color: Color(0xFF10B981), fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(_salaryPlan!.assessment, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: Text('Negotiation Email Script', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700))),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _salaryPlan!.negotiationEmailScript));
                        widget.onShowSnack('Negotiation email copied!', isError: false);
                      },
                      icon: const Icon(Icons.copy_rounded, size: 15),
                      label: const Text('Copy'),
                    ),
                  ],
                ),
                Text(_salaryPlan!.negotiationEmailScript, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5, height: 1.45)),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRoadmapTab() {
    return ListView(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _dreamRoleCtrl,
                style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                decoration: _dec('Dream Role (e.g. Staff AI Engineer)'),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: kPortfolioAccent,
                foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
              onPressed: _generatingRoadmap ? null : _runRoadmap,
              child: Text(_generatingRoadmap ? '...' : 'Build'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...List.generate(_milestones.length, (index) {
          final item = _milestones[index];
          final done = _completedMilestones.contains(index);
          return CheckboxListTile(
            value: done,
            activeColor: kPortfolioAccent,
            tileColor: AppColors.card,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: Text(
              '${item.weekRange}: ${item.title}',
              style: TextStyle(
                color: kPortfolioTextPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(item.deliverable, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
            onChanged: (v) {
              setState(() {
                if (v == true) {
                  _completedMilestones.add(index);
                } else {
                  _completedMilestones.remove(index);
                }
              });
            },
          );
        }),
      ],
    );
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );
}
