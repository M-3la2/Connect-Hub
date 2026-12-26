import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/challenges/data/models/daily_challenge_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Daily Engineering Challenge screen awarding daily XP & streaks.
class DailyChallengeView extends StatefulWidget {
  final UserModel currentUser;

  const DailyChallengeView({super.key, required this.currentUser});

  @override
  State<DailyChallengeView> createState() => _DailyChallengeViewState();
}

class _DailyChallengeViewState extends State<DailyChallengeView> {
  late final DailyChallengeItem _today;
  late final String _dateKey;
  int? _selected;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _today = DailyChallengeItem.forDate();
    _dateKey = DailyChallengeItem.dateKey();
  }

  Future<void> _submit() async {
    if (_selected == null) return;
    final isCorrect = _selected == _today.correctIndex;
    setState(() => _submitted = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.currentUser.uid)
          .collection('daily_challenges')
          .doc(_dateKey)
          .set({
        'challengeId': _today.id,
        'correct': isCorrect,
        'xpEarned': isCorrect ? _today.xpReward : 10,
        'completedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final isCorrect = _submitted && _selected == _today.correctIndex;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Daily Engineering Challenge', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(_today.topic, style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 12)),
                    const Spacer(),
                    Text('+${_today.xpReward} XP • $_dateKey', style: const TextStyle(color: Color(0xFFF97316), fontWeight: FontWeight.w700, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(_today.prompt, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 16, fontWeight: FontWeight.w700, height: 1.45)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...List.generate(_today.options.length, (idx) {
            final selected = _selected == idx;
            Color borderColor = selected ? kPortfolioAccent : AppColors.glassBorder;
            if (_submitted) {
              if (idx == _today.correctIndex) {
                borderColor = const Color(0xFF10B981);
              } else if (selected) {
                borderColor = const Color(0xFFEF4444);
              }
            }
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor, width: selected || _submitted ? 1.6 : 1),
              ),
              child: ListTile(
                title: Text(_today.options[idx], style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5)),
                onTap: _submitted ? null : () => setState(() => _selected = idx),
              ),
            );
          }),
          const SizedBox(height: 8),
          if (!_submitted)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: kPortfolioAccent,
                foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _selected == null ? null : _submit,
              child: const Text('Submit Answer', style: TextStyle(fontWeight: FontWeight.w700)),
            )
          else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: (isCorrect ? const Color(0xFF10B981) : const Color(0xFFF59E0B)).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCorrect ? 'Correct! +${_today.xpReward} XP earned!' : 'Good try! +10 XP for showing up today.',
                    style: TextStyle(
                      color: isCorrect ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                      fontWeight: FontWeight.w800,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(_today.explanation, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13, height: 1.45)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
