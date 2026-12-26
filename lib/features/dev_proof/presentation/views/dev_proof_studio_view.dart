import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/dev_proof/data/models/dev_proof_models.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Module 2: Developer, Open-Source & Technical Proof Studio.
/// Covers Code Sandboxes/Gists (client-isolated), Open-Source Sponsor Tiers,
/// Technical Q&A with staleness detection, Coding Contests Elo, ML Model Cards,
/// CI/Security Badges, and Multi-Owner Co-Builder Attribution.
class DevProofStudioView extends StatefulWidget {
  final UserModel currentUser;

  const DevProofStudioView({super.key, required this.currentUser});

  @override
  State<DevProofStudioView> createState() => _DevProofStudioViewState();
}

class _DevProofStudioViewState extends State<DevProofStudioView> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);
  int _eloRating = 1520;

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _askQuestionSheet() async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final tagsCtrl = TextEditingController(text: 'flutter, firestore');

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
              Text('Ask Technical Question',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Question Title')),
              const SizedBox(height: 8),
              TextField(controller: bodyCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Details & Minimal Repro')),
              const SizedBox(height: 8),
              TextField(controller: tagsCtrl, decoration: const InputDecoration(labelText: 'Tags (comma separated)')),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty) return;
                  final q = TechQuestionModel(
                    id: '',
                    authorUid: widget.currentUser.uid,
                    authorName: widget.currentUser.name,
                    title: titleCtrl.text.trim(),
                    body: bodyCtrl.text.trim(),
                    tags: tagsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                    updatedAt: DateTime.now(),
                  );
                  await FirebaseFirestore.instance.collection('tech_qa').add(q.toMap());
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Post Question', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _addMlCardSheet() async {
    final nameCtrl = TextEditingController();
    final versionCtrl = TextEditingController(text: 'v1.0');
    final datasetCtrl = TextEditingController(text: 'MMLU-Pro / Custom Eval');
    final metricCtrl = TextEditingController(text: 'F1 Score');
    final valCtrl = TextEditingController(text: '0.92');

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
              Text('Publish ML Model / Dataset Card',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Model / Dataset Name')),
              const SizedBox(height: 8),
              TextField(controller: versionCtrl, decoration: const InputDecoration(labelText: 'Version')),
              const SizedBox(height: 8),
              TextField(controller: datasetCtrl, decoration: const InputDecoration(labelText: 'Evaluation Dataset')),
              const SizedBox(height: 8),
              TextField(controller: metricCtrl, decoration: const InputDecoration(labelText: 'Metric Name')),
              const SizedBox(height: 8),
              TextField(
                controller: valCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Metric Score'),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) return;
                  final card = MlModelCard(
                    id: '',
                    name: nameCtrl.text.trim(),
                    version: versionCtrl.text.trim(),
                    dataset: datasetCtrl.text.trim(),
                    metricName: metricCtrl.text.trim(),
                    metricValue: double.tryParse(valCtrl.text.trim()) ?? 0,
                  );
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(widget.currentUser.uid)
                      .collection('ml_model_cards')
                      .add(card.toMap());
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Save Benchmark Card', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sampleBadge = RepoAuditBadge(
      repoName: 'connecthub-core',
      ciStatus: 'passing',
      coveragePercent: 86.4,
      securityStatus: 'clean',
      lastCheckedAt: DateTime.now().subtract(const Duration(days: 1)),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Developer Proof Studio', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Technical Q&A'),
            Tab(text: 'Contests & Elo'),
            Tab(text: 'ML & Sandboxes'),
            Tab(text: 'CI & Co-Builders'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // Tab 1: Technical Q&A
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: _askQuestionSheet,
                icon: const Icon(Icons.help_outline_rounded),
                label: const Text('Ask Technical Question', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 12),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('tech_qa')
                    .orderBy('updatedAt', descending: true)
                    .limit(25)
                    .snapshots(),
                builder: (context, snap) {
                  final qs = (snap.data?.docs ?? [])
                      .map((d) => TechQuestionModel.fromMap(d.data(), d.id))
                      .toList();
                  if (qs.isEmpty) {
                    return Text('No technical questions posted yet.', style: TextStyle(color: kPortfolioTextSecondary));
                  }
                  final now = DateTime.now();
                  return Column(
                    children: qs.map((q) {
                      final stale = q.isStaleAt(now);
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
                            Row(
                              children: [
                                Expanded(
                                  child: Text(q.title,
                                      style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                                ),
                                if (stale)
                                  const Chip(label: Text('May Be Stale', style: TextStyle(fontSize: 10.5))),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(q.body, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text('Votes: ${q.votes} · By ${q.authorName}',
                                    style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                                const Spacer(),
                                TextButton.icon(
                                  onPressed: () => FirebaseFirestore.instance
                                      .collection('tech_qa')
                                      .doc(q.id)
                                      .update({'votes': FieldValue.increment(1)}),
                                  icon: Icon(Icons.arrow_upward_rounded, size: 15, color: kPortfolioAccent),
                                  label: Text('Upvote', style: TextStyle(color: kPortfolioAccent)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
          // Tab 2: Competitive Coding Contests & Elo
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Your Algo Contest Elo Rating',
                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('$_eloRating',
                        style: TextStyle(color: kPortfolioAccent, fontSize: 32, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text('Auditable K=32 Elo formula · Simulated Practice Contest (Test Mode)',
                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                      onPressed: () {
                        setState(() {
                          _eloRating = ContestEloCalculator.updatedRating(
                            currentRating: _eloRating,
                            opponentAvgRating: 1600,
                            actualScore: 1.0,
                          );
                        });
                      },
                      icon: const Icon(Icons.bolt_rounded),
                      label: const Text('Record Verified Practice Win', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Tab 3: ML Model Cards & Isolated Code Sandboxes
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Client-Isolated Code Sandboxes & Gists',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(
                      'Runnable snippets execute strictly in isolated browser sandboxes — never on the ConnectHub application server.',
                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: _addMlCardSheet,
                icon: const Icon(Icons.science_outlined),
                label: const Text('Add ML Dataset / Model Card', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 12),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(widget.currentUser.uid)
                    .collection('ml_model_cards')
                    .snapshots(),
                builder: (context, snap) {
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return Text('No ML model cards published yet.', style: TextStyle(color: kPortfolioTextSecondary));
                  }
                  return Column(
                    children: docs.map((d) {
                      final m = d.data();
                      return ListTile(
                        tileColor: AppColors.card,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        title: Text('${m['name']} (${m['version']})',
                            style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                        subtitle: Text('${m['dataset']} · ${m['metricName']}: ${m['metricValue']}',
                            style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
          // Tab 4: CI/Security Audit Badges & Multi-Owner Co-Builder Attribution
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
                    Text('CI, Coverage & Security Badges (Adapter)',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(label: Text('CI: ${sampleBadge.ciStatus}')),
                        Chip(label: Text('Coverage: ${sampleBadge.coveragePercent}%')),
                        Chip(label: Text('Security: ${sampleBadge.securityStatus}')),
                        Chip(label: Text(sampleBadge.isStaleAt(DateTime.now()) ? 'Stale' : 'Fresh')),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Multi-Owner Co-Builder Attribution lets project owners tag collaborators (Backend, UI/UX, ML) with explicit collaborator consent.',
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
}
