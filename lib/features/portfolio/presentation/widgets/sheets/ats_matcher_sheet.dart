import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connecthub/core/services/connecthub_ai_client.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/data/models/experience_model.dart';
import 'package:connecthub/features/portfolio/data/models/project_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Opens the Job Description ATS Matcher & Skill-Gap Coach modal sheet.
Future<void> showAtsMatcherSheet({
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
      child: _AtsMatcherBody(user: user, onShowSnack: onShowSnack),
    ),
  );
}

class _AtsMatcherBody extends StatefulWidget {
  final UserModel user;
  final Function(String, {required bool isError}) onShowSnack;

  const _AtsMatcherBody({required this.user, required this.onShowSnack});

  @override
  State<_AtsMatcherBody> createState() => _AtsMatcherBodyState();
}

class _AtsMatcherBodyState extends State<_AtsMatcherBody> {
  final _jdController = TextEditingController();
  final _aiClient = ConnectHubAiClient();

  bool _analyzing = false;
  AtsAnalysisResult? _result;

  @override
  void dispose() {
    _jdController.dispose();
    super.dispose();
  }

  Future<void> _runAnalysis() async {
    final jd = _jdController.text.trim();
    if (jd.length < 20) {
      widget.onShowSnack('Paste at least 20 characters of a job description.', isError: true);
      return;
    }

    setState(() => _analyzing = true);
    try {
      final db = FirebaseFirestore.instance;
      final snaps = await Future.wait([
        db.collection('users').doc(widget.user.uid).collection('projects').get(),
        db.collection('users').doc(widget.user.uid).collection('experience').get(),
      ]);
      final projects = snaps[0].docs.map(ProjectModel.fromDoc).map((p) => p.toMap()).toList();
      final experiences = snaps[1].docs.map(ExperienceModel.fromDoc).map((e) => e.toMap()).toList();

      final snapshot = {
        'name': widget.user.name,
        'headline': widget.user.headline,
        'about': widget.user.about,
        'bio': widget.user.bio,
        'skills': widget.user.skills,
        'projects': projects,
        'experience': experiences,
      };

      final res = await _aiClient.analyzeAts(
        jobDescription: jd,
        portfolioSnapshot: snapshot,
      );

      if (mounted) {
        setState(() {
          _result = res;
          _analyzing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _analyzing = false);
        widget.onShowSnack('ATS analysis failed: $e', isError: true);
      }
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
              'AI ATS Job Matcher & Coach',
              style: TextStyle(
                color: kPortfolioTextPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Paste a job description to score your verified portfolio, spot missing skills, and get tailored bullets + a cover letter.',
              style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                children: [
                  TextField(
                    controller: _jdController,
                    maxLines: 5,
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                    decoration: InputDecoration(
                      hintText: 'Paste the target job description here...',
                      hintStyle: TextStyle(color: kPortfolioTextMuted, fontSize: 13),
                      filled: true,
                      fillColor: AppColors.card,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: AppColors.glassBorder),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPortfolioAccent,
                        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _analyzing ? null : _runAnalysis,
                      icon: _analyzing
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.radar_rounded, size: 18),
                      label: Text(
                        _analyzing ? 'Analyzing Match...' : 'Analyze ATS Match',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  if (_result != null) ...[
                    const SizedBox(height: 20),
                    _buildResultView(_result!),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultView(AtsAnalysisResult res) {
    final scoreColor = res.matchScore >= 75
        ? const Color(0xFF10B981)
        : (res.matchScore >= 50 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scoreColor.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: scoreColor.withValues(alpha: 0.15),
                child: Text(
                  '${res.matchScore}%',
                  style: TextStyle(color: scoreColor, fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ATS Compatibility Score',
                      style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${res.matchedSkills.length} matched skills • ${res.missingSkills.length} skill gaps detected',
                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (res.matchedSkills.isNotEmpty) ...[
          const SizedBox(height: 14),
          _sectionTitle('Matched Skills'),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: res.matchedSkills
                .map((s) => _chip(s, const Color(0xFF10B981)))
                .toList(),
          ),
        ],
        if (res.missingSkills.isNotEmpty) ...[
          const SizedBox(height: 14),
          _sectionTitle('Missing Skills / Gaps'),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: res.missingSkills
                .map((s) => _chip(s, const Color(0xFFF59E0B)))
                .toList(),
          ),
        ],
        if (res.tailoredBullets.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _sectionTitle('Tailored Resume Bullets')),
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: res.tailoredBullets.map((b) => '- $b').join('\n')));
                  widget.onShowSnack('Tailored bullets copied!', isError: false);
                },
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: const Text('Copy'),
              ),
            ],
          ),
          ...res.tailoredBullets.map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• $b', style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13, height: 1.4)),
              )),
        ],
        if (res.coverLetterDraft.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _sectionTitle('Cover Letter Draft')),
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: res.coverLetterDraft));
                  widget.onShowSnack('Cover letter copied!', isError: false);
                },
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: const Text('Copy'),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Text(
              res.coverLetterDraft,
              style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5, height: 1.5),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: TextStyle(color: kPortfolioTextPrimary, fontSize: 14, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
