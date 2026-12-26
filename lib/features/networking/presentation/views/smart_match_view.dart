import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/networking/data/models/smart_match_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Weekly AI 1:1 Smart Networking Matchmaking screen (inspired by Lunchclub).
class SmartMatchView extends StatefulWidget {
  final UserModel currentUser;

  const SmartMatchView({super.key, required this.currentUser});

  @override
  State<SmartMatchView> createState() => _SmartMatchViewState();
}

class _SmartMatchViewState extends State<SmartMatchView> {
  String _selectedGoal = SmartMatchService.goals.first;
  bool _joining = false;

  CollectionReference<Map<String, dynamic>> get _poolCol =>
      FirebaseFirestore.instance.collection('networking_pool');

  Future<void> _optInThisWeek() async {
    setState(() => _joining = true);
    try {
      final profile = SmartMatchProfile(
        uid: widget.currentUser.uid,
        name: widget.currentUser.name,
        headline: widget.currentUser.headline,
        goal: _selectedGoal,
        skills: widget.currentUser.skills,
      );
      await _poolCol.doc(widget.currentUser.uid).set(profile.toMap(), SetOptions(merge: true));
      if (mounted) {
        setState(() => _joining = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Opted in for "$_selectedGoal" matches this week!')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _joining = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = SmartMatchProfile(
      uid: widget.currentUser.uid,
      name: widget.currentUser.name,
      headline: widget.currentUser.headline,
      goal: _selectedGoal,
      skills: widget.currentUser.skills,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Weekly 1:1 Smart Match', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pick Your Weekly Networking Goal',
                  style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: SmartMatchService.goals.map((g) {
                    final selected = g == _selectedGoal;
                    return ChoiceChip(
                      label: Text(g),
                      selected: selected,
                      onSelected: (_) => setState(() => _selectedGoal = g),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPortfolioAccent,
                      foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _joining ? null : _optInThisWeek,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                    label: Text(_joining ? 'Joining Pool...' : 'Join This Week\'s 1:1 Match Pool', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Recommended 1:1 Matches', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 10),
          StreamBuilder<QuerySnapshot>(
            stream: _poolCol.limit(40).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
              }
              final pool = (snapshot.data?.docs ?? const []).map(SmartMatchProfile.fromDoc).toList();
              final matches = SmartMatchService.rankMatches(me: me, pool: pool);

              if (matches.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'No other builders in the pool yet — join above and invite teammates to match!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kPortfolioTextMuted),
                  ),
                );
              }

              return Column(
                children: matches.map((m) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(m.peer.name, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                                child: Text(
                                  '${m.compatibilityPercent}% Match',
                                  style: const TextStyle(color: Color(0xFF10B981), fontSize: 11.5, fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          if (m.peer.headline != null)
                            Text(m.peer.headline!, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
                          const SizedBox(height: 6),
                          Text('Goal: ${m.peer.goal}', style: TextStyle(color: kPortfolioAccent, fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          Text(m.icebreaker, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5, fontStyle: FontStyle.italic)),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: m.icebreaker));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Icebreaker copied!')),
                                );
                              },
                              icon: const Icon(Icons.copy_rounded, size: 15),
                              label: const Text('Copy Icebreaker'),
                            ),
                          ),
                        ],
                      ),
                    )).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
