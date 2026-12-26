import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/assessments/data/models/skill_assessment_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Timed Skill Assessment Quizzes + Verifiable Digital Badges screen.
class SkillAssessmentView extends StatefulWidget {
  final UserModel currentUser;

  const SkillAssessmentView({super.key, required this.currentUser});

  @override
  State<SkillAssessmentView> createState() => _SkillAssessmentViewState();
}

class _SkillAssessmentViewState extends State<SkillAssessmentView> {
  SkillAssessmentTrack? _activeTrack;
  final Map<int, int> _answers = <int, int>{};
  int _secondsLeft = 0;
  Timer? _timer;
  VerifiedSkillBadge? _lastEarned;

  CollectionReference<Map<String, dynamic>> get _badgesCol => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.currentUser.uid)
      .collection('skill_badges');

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTrack(SkillAssessmentTrack track) {
    _timer?.cancel();
    setState(() {
      _activeTrack = track;
      _answers.clear();
      _lastEarned = null;
      _secondsLeft = track.durationSeconds;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        _submitQuiz();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _submitQuiz() async {
    final track = _activeTrack;
    if (track == null) return;
    _timer?.cancel();

    final badge = VerifiedSkillBadge.evaluate(
      track: track,
      answers: _answers,
      uid: widget.currentUser.uid,
    );

    try {
      if (badge.scorePercent >= 60) {
        await _badgesCol.doc(badge.id).set(badge.toMap(), SetOptions(merge: true));
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        _lastEarned = badge;
        _activeTrack = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Verified Skill Assessments', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        actions: [
          if (_activeTrack != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '${_secondsLeft ~/ 60}:${(_secondsLeft % 60).toString().padLeft(2, '0')}',
                  style: const TextStyle(color: Color(0xFFF59E0B), fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ),
        ],
      ),
      body: _activeTrack != null ? _buildQuizBody(_activeTrack!) : _buildTracksLobby(),
    );
  }

  Widget _buildTracksLobby() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_lastEarned != null) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _lastEarned!.scorePercent >= 60
                    ? const Color(0xFF10B981)
                    : const Color(0xFFF59E0B),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_lastEarned!.trackTitle}: ${_lastEarned!.scorePercent}% (${_lastEarned!.tierLabel})',
                  style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15.5),
                ),
                const SizedBox(height: 4),
                Text(
                  _lastEarned!.scorePercent >= 60
                      ? 'Credential saved! Verify ID: ${_lastEarned!.verificationCode}'
                      : 'Score 60%+ to unlock your verifiable credential badge. Try again!',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        Text('Available Timed Assessments', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 10),
        ...SkillAssessmentTrack.tracks.map((track) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(track.title, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
                        Text(
                          '${track.questions.length} questions • ${track.durationSeconds ~/ 60} min timed',
                          style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPortfolioAccent,
                      foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                    ),
                    onPressed: () => _startTrack(track),
                    child: const Text('Start Quiz'),
                  ),
                ],
              ),
            )),
        const SizedBox(height: 16),
        Text('Your Earned Verifiable Badges', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 10),
        StreamBuilder<QuerySnapshot>(
          stream: _badgesCol.snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? const [];
            if (docs.isEmpty) {
              return Text('Pass an assessment (60%+) to earn your first verifiable badge.', style: TextStyle(color: kPortfolioTextMuted, fontSize: 13));
            }
            final badges = docs.map(VerifiedSkillBadge.fromDoc).toList();
            return Column(
              children: badges.map((b) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.45)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.workspace_premium_rounded, color: Color(0xFF10B981), size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${b.trackTitle} • ${b.scorePercent}% (${b.tierLabel})', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                              Text('Verify ID: ${b.verificationCode}', style: TextStyle(color: kPortfolioTextMuted, fontSize: 11.5)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildQuizBody(SkillAssessmentTrack track) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ...List.generate(track.questions.length, (qIdx) {
          final q = track.questions[qIdx];
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Q${qIdx + 1}. ${q.prompt}', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                const SizedBox(height: 8),
                ...List.generate(q.options.length, (optIdx) {
                  final selected = _answers[qIdx] == optIdx;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      selected ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: selected ? kPortfolioAccent : kPortfolioTextMuted,
                      size: 20,
                    ),
                    title: Text(q.options[optIdx], style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                    onTap: () => setState(() => _answers[qIdx] = optIdx),
                  );
                }),
              ],
            ),
          );
        }),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: kPortfolioAccent,
            foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _submitQuiz,
          child: const Text('Submit Assessment', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
