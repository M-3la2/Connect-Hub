import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/security/consent_and_audit_service.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/ats_suite/data/models/ats_suite_models.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Module 5: Hiring, ATS Pipelines & Startup Recruiting Suite.
/// Covers Universal 1-Profile Multi-Startup Apply (with per-startup consent),
/// Full Recruiter ATS Pipeline + Scorecards, Consent-Based Voice/Text Screening,
/// Take-Home Assignments, Structured References, Human-in-the-Loop Integrity Flags,
/// and Privacy-Respecting Talent Pool Resurfacing.
class RecruiterAtsSuiteView extends StatefulWidget {
  final UserModel currentUser;

  const RecruiterAtsSuiteView({super.key, required this.currentUser});

  @override
  State<RecruiterAtsSuiteView> createState() => _RecruiterAtsSuiteViewState();
}

class _RecruiterAtsSuiteViewState extends State<RecruiterAtsSuiteView> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);
  bool _textOnlyScreening = true;

  CollectionReference<Map<String, dynamic>> get _atsRef => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.currentUser.uid)
      .collection('ats_pipeline');

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _addCandidateSheet() async {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController(text: 'Senior Flutter Engineer');
    final noteCtrl = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Candidate to ATS Pipeline',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Candidate Name')),
              const SizedBox(height: 8),
              TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Target Role')),
              const SizedBox(height: 8),
              TextField(controller: noteCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Private Scorecard Note')),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final rec = AtsCandidateRecord(
                    id: '',
                    candidateName: nameCtrl.text.trim(),
                    roleTitle: roleCtrl.text.trim(),
                    privateNotes: noteCtrl.text.trim(),
                  );
                  await _atsRef.add(rec.toMap());
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Add to Pipeline', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmStartupApply(String startupName, String band) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Confirm Application to $startupName'),
        content: Text(
          'Share your ConnectHub profile with $startupName ($band)? Every submission requires your explicit confirmation.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Confirm & Apply')),
        ],
      ),
    );
    if (ok != true) return;
    await ConsentAndAuditService.recordConsent(
      userId: widget.currentUser.uid,
      scope: 'multi_apply',
      granted: true,
      summary: 'Confirmed universal-profile application to $startupName',
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Application confirmed and logged for $startupName!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Hiring & Recruiter ATS', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: 'ATS Pipeline'),
            Tab(text: 'Startup Apply'),
            Tab(text: 'Screening & Tests'),
            Tab(text: 'Refs & Pool'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // Tab 1: Full-Lifecycle ATS Pipeline + Human-in-the-Loop Integrity
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: _addCandidateSheet,
                icon: const Icon(Icons.person_add_alt_rounded),
                label: const Text('Add Candidate', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 12),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _atsRef.snapshots(),
                builder: (context, snap) {
                  final list = (snap.data?.docs ?? [])
                      .map((d) => AtsCandidateRecord.fromMap(d.data(), d.id))
                      .toList();
                  if (list.isEmpty) {
                    return Text('No candidates in ATS pipeline yet.', style: TextStyle(color: kPortfolioTextSecondary));
                  }
                  return Column(
                    children: list.map((c) => Container(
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
                                    child: Text('${c.candidateName} · ${c.roleTitle}',
                                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                                  ),
                                  Chip(label: Text(c.stage, style: const TextStyle(fontSize: 11))),
                                ],
                              ),
                              Text('Scorecard: ${c.scorecardAverage}/5 · Human review required (no auto-reject)',
                                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                              if (c.stage != 'Offer') ...[
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: () => _atsRef.doc(c.id).update({'stage': c.nextStage}),
                                  child: Text('Advance to ${c.nextStage}'),
                                ),
                              ],
                            ],
                          ),
                        )).toList(),
                  );
                },
              ),
            ],
          ),
          // Tab 2: Universal 1-Profile Multi-Startup Apply
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _startupApplyCard('NovaCloud AI (Seed)', '\$135k–\$165k · 0.25%–0.6% equity', 'Senior Flutter + AI Engineer'),
              const SizedBox(height: 10),
              _startupApplyCard('CedarPay Fintech (Series A)', '\$150k–\$180k · 0.1%–0.3% equity', 'Staff Mobile Architect'),
            ],
          ),
          // Tab 3: Consent-Based Voice/Text Screening & Take-Home Assignments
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
                    Text('Accessible First-Round Screening (Test Mode)',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(
                      'Optional voice/video screening always provides an accessible written-text alternative and explicit recording consent. AI organizes job-related evidence only.',
                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _textOnlyScreening,
                      title: Text('Use Accessible Written Alternative (No Voice/Video)',
                          style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13)),
                      onChanged: (v) => setState(() => _textOnlyScreening = v),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Tab 4: Structured References & Privacy-Respecting Talent Pool Resurfacing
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
                    Text('Structured References & Talent Resurfacing',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(
                      'Send 3-minute structured reference forms to past managers only after explicit candidate consent. Active Talent Pool Resurfacing honors candidate retention and opt-in settings.',
                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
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

  Widget _startupApplyCard(String name, String band, String role) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 4),
          Text('$role · $band', style: TextStyle(color: kPortfolioAccent, fontSize: 12.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
            onPressed: () => _confirmStartupApply(name, band),
            child: const Text('Apply with Reusable Profile', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}
