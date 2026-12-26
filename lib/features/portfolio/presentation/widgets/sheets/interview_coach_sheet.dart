import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/services/connecthub_ai_client.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/data/models/project_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Opens the interactive AI Mock Interview Coach modal sheet.
Future<void> showInterviewCoachSheet({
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
      child: _InterviewCoachBody(user: user, onShowSnack: onShowSnack),
    ),
  );
}

class _InterviewCoachBody extends StatefulWidget {
  final UserModel user;
  final Function(String, {required bool isError}) onShowSnack;

  const _InterviewCoachBody({required this.user, required this.onShowSnack});

  @override
  State<_InterviewCoachBody> createState() => _InterviewCoachBodyState();
}

class _InterviewCoachBodyState extends State<_InterviewCoachBody> {
  late final TextEditingController _roleCtrl;
  final _answerCtrl = TextEditingController();
  final _aiClient = ConnectHubAiClient();

  bool _loadingQuestions = false;
  bool _evaluating = false;
  List<MockInterviewQuestion> _questions = const [];
  int _currentIndex = 0;
  MockInterviewEvaluation? _evaluation;
  Map<String, dynamic> _snapshot = const {};

  @override
  void initState() {
    super.initState();
    _roleCtrl = TextEditingController(
      text: widget.user.headline?.trim().isNotEmpty == true
          ? widget.user.headline!.trim()
          : 'Software Engineer',
    );
  }

  @override
  void dispose() {
    _roleCtrl.dispose();
    _answerCtrl.dispose();
    super.dispose();
  }

  Future<void> _startInterview() async {
    final role = _roleCtrl.text.trim();
    if (role.isEmpty) return;

    setState(() {
      _loadingQuestions = true;
      _evaluation = null;
      _currentIndex = 0;
    });

    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.uid)
          .collection('projects')
          .get();
      final projects = snap.docs.map(ProjectModel.fromDoc).map((p) => p.toMap()).toList();
      _snapshot = {
        'name': widget.user.name,
        'headline': widget.user.headline,
        'skills': widget.user.skills,
        'projects': projects,
      };

      final questions = await _aiClient.startMockInterview(
        targetRole: role,
        portfolioSnapshot: _snapshot,
      );
      if (mounted) {
        setState(() {
          _questions = questions;
          _loadingQuestions = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingQuestions = false);
        widget.onShowSnack('Could not start interview: $e', isError: true);
      }
    }
  }

  Future<void> _evaluateCurrentAnswer() async {
    final answer = _answerCtrl.text.trim();
    if (answer.length < 5) {
      widget.onShowSnack('Write a short answer before requesting feedback.', isError: true);
      return;
    }

    setState(() => _evaluating = true);
    final res = await _aiClient.evaluateInterviewAnswer(
      targetRole: _roleCtrl.text.trim(),
      question: _questions[_currentIndex].question,
      candidateAnswer: answer,
      portfolioSnapshot: _snapshot,
    );
    if (mounted) {
      setState(() {
        _evaluation = res;
        _evaluating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.glassBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'AI Mock Interview Coach',
              style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Practice technical & STAR questions tailored to your actual projects with live AI scoring.',
              style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _roleCtrl,
                          style: TextStyle(color: kPortfolioTextPrimary, fontSize: 14),
                          decoration: InputDecoration(
                            labelText: 'Target Role',
                            filled: true,
                            fillColor: AppColors.card,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPortfolioAccent,
                          foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: _loadingQuestions ? null : _startInterview,
                        child: Text(_loadingQuestions ? '...' : 'Start', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  if (_questions.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.45)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Question ${_currentIndex + 1} of ${_questions.length}',
                                style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 12),
                              ),
                              const Spacer(),
                              Text(
                                _questions[_currentIndex].category.toUpperCase(),
                                style: TextStyle(color: kPortfolioTextMuted, fontSize: 11, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _questions[_currentIndex].question,
                            style: TextStyle(color: kPortfolioTextPrimary, fontSize: 15, fontWeight: FontWeight.w600, height: 1.45),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _answerCtrl,
                      maxLines: 4,
                      style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'Type your answer here (use STAR & concrete metrics)...',
                        hintStyle: TextStyle(color: kPortfolioTextMuted, fontSize: 13),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPortfolioAccent,
                              foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _evaluating ? null : _evaluateCurrentAnswer,
                            icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                            label: Text(_evaluating ? 'Scoring...' : 'Evaluate Answer', style: const TextStyle(fontWeight: FontWeight.w700)),
                          ),
                        ),
                        if (_currentIndex + 1 < _questions.length) ...[
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _currentIndex++;
                                _evaluation = null;
                                _answerCtrl.clear();
                              });
                            },
                            child: const Text('Next ->'),
                          ),
                        ],
                      ],
                    ),
                  ],
                  if (_evaluation != null) ...[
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
                            'Score: ${_evaluation!.score}/100',
                            style: const TextStyle(color: Color(0xFF10B981), fontSize: 16, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          ..._evaluation!.strengths.map((s) => Text('+ $s', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 12.5))),
                          const SizedBox(height: 6),
                          ..._evaluation!.improvements.map((i) => Text('! $i', style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 12.5))),
                          if (_evaluation!.sampleStrongAnswer.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text('Model Answer:', style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w700, fontSize: 12.5)),
                            const SizedBox(height: 4),
                            Text(_evaluation!.sampleStrongAnswer, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5, height: 1.45)),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
