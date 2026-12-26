import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connecthub/core/services/connecthub_ai_client.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// AI Cold Outreach & Recruiter Follow-Up Sequence Generator (inspired by Clay).
Future<void> showOutreachGeneratorSheet({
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
      heightFactor: 0.85,
      child: _OutreachGeneratorBody(user: user, onShowSnack: onShowSnack),
    ),
  );
}

class _OutreachGeneratorBody extends StatefulWidget {
  final UserModel user;
  final Function(String, {required bool isError}) onShowSnack;

  const _OutreachGeneratorBody({required this.user, required this.onShowSnack});

  @override
  State<_OutreachGeneratorBody> createState() => _OutreachGeneratorBodyState();
}

class _OutreachGeneratorBodyState extends State<_OutreachGeneratorBody> {
  final _recipientCtrl = TextEditingController();
  final _companyCtrl = TextEditingController();
  late final TextEditingController _roleCtrl;
  final _aiClient = ConnectHubAiClient();

  bool _generating = false;
  List<OutreachMessageStep> _steps = const [];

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
    _recipientCtrl.dispose();
    _companyCtrl.dispose();
    _roleCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_recipientCtrl.text.trim().isEmpty || _companyCtrl.text.trim().isEmpty) {
      widget.onShowSnack('Enter both recipient name and company.', isError: true);
      return;
    }
    setState(() => _generating = true);
    final res = await _aiClient.generateOutreachSequence(
      recipientName: _recipientCtrl.text.trim(),
      company: _companyCtrl.text.trim(),
      targetRole: _roleCtrl.text.trim(),
      portfolioSnapshot: {
        'name': widget.user.name,
        'headline': widget.user.headline,
        'skills': widget.user.skills,
      },
    );
    if (mounted) {
      setState(() {
        _steps = res;
        _generating = false;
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
                decoration: BoxDecoration(color: AppColors.glassBorder, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text('AI Cold Outreach Generator', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Generate a 3-step recruiter/founder DM & follow-up sequence.', style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: [
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _recipientCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Recruiter / Founder'))),
                      const SizedBox(width: 8),
                      Expanded(child: TextField(controller: _companyCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Company'))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(controller: _roleCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Target Role')),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPortfolioAccent,
                      foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _generating ? null : _generate,
                    icon: const Icon(Icons.send_time_extension_rounded, size: 18),
                    label: Text(_generating ? 'Drafting Sequence...' : 'Generate 3-Step Sequence', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 16),
                  ..._steps.map((s) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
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
                                Expanded(child: Text(s.stepLabel, style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 12.5))),
                                TextButton.icon(
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(text: '${s.subject}\n\n${s.message}'));
                                    widget.onShowSnack('${s.stepLabel} copied!', isError: false);
                                  },
                                  icon: const Icon(Icons.copy_rounded, size: 14),
                                  label: const Text('Copy'),
                                ),
                              ],
                            ),
                            Text('Subject: ${s.subject}', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 13)),
                            const SizedBox(height: 6),
                            Text(s.message, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5, height: 1.45)),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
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
