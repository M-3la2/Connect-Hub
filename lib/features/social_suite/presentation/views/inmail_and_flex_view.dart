import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/social_suite/data/models/social_suite_models.dart';

/// Module 1 Suite: Collaborative Articles, Metered InMail Credits (Guaranteed-Response Refund),
/// Weighted Endorsements, and Granular Job Flexibility Preferences.
class InMailAndFlexView extends StatefulWidget {
  final UserModel currentUser;

  const InMailAndFlexView({super.key, required this.currentUser});

  @override
  State<InMailAndFlexView> createState() => _InMailAndFlexViewState();
}

class _InMailAndFlexViewState extends State<InMailAndFlexView> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 3, vsync: this);
  bool _fourDay = false;
  bool _flexitime = true;
  bool _partTime = false;
  bool _miniJobs = false;
  bool _careerChanger = false;
  int _creditsRemaining = 5;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _saveFlexPrefs() async {
    final prefs = JobFlexibilityPrefs(
      fourDayWeek: _fourDay,
      flexitime: _flexitime,
      partTime: _partTime,
      miniJobs: _miniJobs,
      careerChangerFriendly: _careerChanger,
    );
    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.currentUser.uid)
        .collection('preferences')
        .doc('job_flexibility')
        .set(prefs.toMap(), SetOptions(merge: true));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Job flexibility preferences saved!')),
      );
    }
  }

  Future<void> _sendInMailSheet() async {
    final recipientCtrl = TextEditingController();
    final subjectCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    int windowHours = 72;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Send Metered Intro / InMail (1 Credit)',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(
                  'Guarantees a response (not a positive response) within the chosen window, or your credit is automatically refunded.',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12),
                ),
                const SizedBox(height: 10),
                TextField(controller: recipientCtrl, decoration: const InputDecoration(labelText: 'Recipient Name / Handle')),
                const SizedBox(height: 8),
                TextField(controller: subjectCtrl, decoration: const InputDecoration(labelText: 'Subject')),
                const SizedBox(height: 8),
                TextField(controller: bodyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Message')),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  initialValue: windowHours,
                  decoration: const InputDecoration(labelText: 'Response Refund Window'),
                  items: const [48, 72, 120]
                      .map((h) => DropdownMenuItem(value: h, child: Text('$h hours')))
                      .toList(),
                  onChanged: (v) => setSheetState(() => windowHours = v ?? 72),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (_creditsRemaining <= 0 || recipientCtrl.text.trim().isEmpty) return;
                    final msg = InMailCreditMessage(
                      id: '',
                      senderUid: widget.currentUser.uid,
                      recipientName: recipientCtrl.text.trim(),
                      subject: subjectCtrl.text.trim(),
                      body: bodyCtrl.text.trim(),
                      guaranteedResponseHours: windowHours,
                      sentAt: DateTime.now(),
                    );
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(widget.currentUser.uid)
                        .collection('inmail_credits')
                        .add(msg.toMap());
                    setState(() => _creditsRemaining--);
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Spend 1 Credit & Send', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _addCollabArticleSheet() async {
    final titleCtrl = TextEditingController();
    final promptCtrl = TextEditingController(text: 'Share one architectural lesson learned scaling mobile apps');
    final draftCtrl = TextEditingController();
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
              Text('Start Collaborative Article',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Article Title')),
              const SizedBox(height: 8),
              TextField(controller: promptCtrl, decoration: const InputDecoration(labelText: 'Contributor Prompt')),
              const SizedBox(height: 8),
              TextField(controller: draftCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Opening Contribution')),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty) return;
                  await FirebaseFirestore.instance.collection('collab_articles').add({
                    'title': titleCtrl.text.trim(),
                    'prompt': promptCtrl.text.trim(),
                    'contributors': [widget.currentUser.name],
                    'contributions': ['${widget.currentUser.name}: ${draftCtrl.text.trim()}'],
                    'authorUid': widget.currentUser.uid,
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Publish Collaborative Prompt', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Social Pro & Flexibility', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'InMail Credits'),
            Tab(text: 'Collab Articles'),
            Tab(text: 'Job Flexibility'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // Tab 1: Metered InMail Credits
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
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Available Intro Credits: $_creditsRemaining',
                              style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                          Text('Auto-refunds if recipient does not respond within window.',
                              style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                      onPressed: _sendInMailSheet,
                      child: const Text('Compose', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(widget.currentUser.uid)
                    .collection('inmail_credits')
                    .snapshots(),
                builder: (context, snap) {
                  final items = (snap.data?.docs ?? [])
                      .map((d) => InMailCreditMessage.fromMap(d.data(), d.id))
                      .toList();
                  if (items.isEmpty) {
                    return Text('No metered intros sent yet.', style: TextStyle(color: kPortfolioTextSecondary));
                  }
                  return Column(
                    children: items.map((m) {
                      final refund = m.isRefundEligibleAt(DateTime.now());
                      return ListTile(
                        tileColor: AppColors.card,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        title: Text('${m.recipientName} · ${m.subject}',
                            style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          refund ? 'No response within ${m.guaranteedResponseHours}h — Credit Refund Eligible' : 'Awaiting response (${m.guaranteedResponseHours}h SLA)',
                          style: TextStyle(color: refund ? const Color(0xFF10B981) : kPortfolioTextSecondary, fontSize: 12),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
          // Tab 2: Collaborative Articles
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: _addCollabArticleSheet,
                icon: const Icon(Icons.edit_note_rounded),
                label: const Text('New Collaborative Article', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 12),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('collab_articles')
                    .orderBy('createdAt', descending: true)
                    .limit(20)
                    .snapshots(),
                builder: (context, snap) {
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return Text('No collaborative articles yet.', style: TextStyle(color: kPortfolioTextSecondary));
                  }
                  return Column(
                    children: docs.map((d) {
                      final data = d.data();
                      final contributors = List<String>.from(data['contributors'] ?? const []);
                      return Container(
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
                            Text((data['title'] ?? '').toString(),
                                style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text((data['prompt'] ?? '').toString(),
                                style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
                            const SizedBox(height: 6),
                            Text('Contributors: ${contributors.join(', ')}',
                                style: TextStyle(color: kPortfolioAccent, fontSize: 12, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
          // Tab 3: Granular Job Flexibility Preferences
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SwitchListTile(
                value: _fourDay,
                title: Text('4-Day Work Week', style: TextStyle(color: kPortfolioTextPrimary)),
                onChanged: (v) => setState(() => _fourDay = v),
              ),
              SwitchListTile(
                value: _flexitime,
                title: Text('Flexitime / Async Hours', style: TextStyle(color: kPortfolioTextPrimary)),
                onChanged: (v) => setState(() => _flexitime = v),
              ),
              SwitchListTile(
                value: _partTime,
                title: Text('Part-Time / Fractional', style: TextStyle(color: kPortfolioTextPrimary)),
                onChanged: (v) => setState(() => _partTime = v),
              ),
              SwitchListTile(
                value: _miniJobs,
                title: Text('Micro-Projects / Mini-Jobs', style: TextStyle(color: kPortfolioTextPrimary)),
                onChanged: (v) => setState(() => _miniJobs = v),
              ),
              SwitchListTile(
                value: _careerChanger,
                title: Text('Career-Changer Friendly Pathways', style: TextStyle(color: kPortfolioTextPrimary)),
                onChanged: (v) => setState(() => _careerChanger = v),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPortfolioAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _saveFlexPrefs,
                child: const Text('Save Flexibility Preferences', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
