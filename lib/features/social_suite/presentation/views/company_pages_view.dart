import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/social_suite/data/models/social_suite_models.dart';

/// Rich Company & Team Pages + Mission-First Casual Coffee Visit Matching.
class CompanyPagesView extends StatefulWidget {
  final UserModel currentUser;

  const CompanyPagesView({super.key, required this.currentUser});

  @override
  State<CompanyPagesView> createState() => _CompanyPagesViewState();
}

class _CompanyPagesViewState extends State<CompanyPagesView> {
  CollectionReference<Map<String, dynamic>> get _ref =>
      FirebaseFirestore.instance.collection('company_pages');

  Future<void> _createCompanySheet() async {
    final nameCtrl = TextEditingController();
    final missionCtrl = TextEditingController();
    final stackCtrl = TextEditingController(text: 'Flutter, TypeScript, Postgres');
    final videoCtrl = TextEditingController();
    String band = '11–50';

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
                Text('Create Company / Team Page',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Company Name')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: band,
                  decoration: const InputDecoration(labelText: 'Headcount Band'),
                  items: const ['1–10', '11–50', '51–200', '201–1000', '1000+']
                      .map((b) => DropdownMenuItem(value: b, child: Text('$b people')))
                      .toList(),
                  onChanged: (v) => setSheetState(() => band = v ?? band),
                ),
                const SizedBox(height: 8),
                TextField(controller: missionCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Mission')),
                const SizedBox(height: 8),
                TextField(controller: stackCtrl, decoration: const InputDecoration(labelText: 'Tech Stack (comma separated)')),
                const SizedBox(height: 8),
                TextField(controller: videoCtrl, decoration: const InputDecoration(labelText: 'Culture Video URL (optional)')),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final model = CompanyPageModel(
                      id: '',
                      adminUid: widget.currentUser.uid,
                      name: nameCtrl.text.trim(),
                      headcountBand: band,
                      mission: missionCtrl.text.trim(),
                      cultureVideoUrl: videoCtrl.text.trim(),
                      techStack: stackCtrl.text
                          .split(',')
                          .map((e) => e.trim())
                          .where((e) => e.isNotEmpty)
                          .toList(),
                      followerUids: [widget.currentUser.uid],
                    );
                    await _ref.add(model.toMap());
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Publish Company Page', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _requestCoffeeVisit(CompanyPageModel company) async {
    final noteCtrl = TextEditingController(text: 'Would love a 20-min casual intro chat about your engineering culture.');
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text('Casual Coffee Visit · ${company.name}'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Intro Note (no formal resume required)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await _ref.doc(company.id).collection('coffee_visits').add({
                'requesterUid': widget.currentUser.uid,
                'requesterName': widget.currentUser.name,
                'note': noteCtrl.text.trim(),
                'status': 'pending',
                'createdAt': FieldValue.serverTimestamp(),
              });
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Casual Coffee Visit requested with ${company.name}!')),
                );
              }
            },
            child: const Text('Send Request'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Companies & Coffee Visits', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Create Company Page',
            onPressed: _createCompanySheet,
            icon: Icon(Icons.add_business_rounded, color: kPortfolioAccent),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _ref.limit(40).snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final pages = (snap.data?.docs ?? [])
              .map((d) => CompanyPageModel.fromMap(d.data(), d.id))
              .toList();
          if (pages.isEmpty) {
            return Center(
              child: ElevatedButton.icon(
                onPressed: _createCompanySheet,
                icon: const Icon(Icons.business_rounded),
                label: const Text('Create First Company Page'),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: pages.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final c = pages[i];
              final following = c.followerUids.contains(widget.currentUser.uid);
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(c.name,
                              style: TextStyle(
                                  color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 16)),
                        ),
                        Text('${c.headcountBand} people',
                            style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(c.mission, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                    if (c.techStack.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: c.techStack
                            .map((s) => Chip(label: Text(s, style: const TextStyle(fontSize: 11))))
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () => _ref.doc(c.id).update({
                            'followerUids': following
                                ? FieldValue.arrayRemove([widget.currentUser.uid])
                                : FieldValue.arrayUnion([widget.currentUser.uid]),
                          }),
                          child: Text(following ? 'Following (${c.followerUids.length})' : 'Follow (${c.followerUids.length})'),
                        ),
                        const SizedBox(width: 8),
                        if (c.coffeeVisitsOpen)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kPortfolioAccent,
                              foregroundColor: Colors.black,
                            ),
                            onPressed: () => _requestCoffeeVisit(c),
                            icon: const Icon(Icons.coffee_rounded, size: 16),
                            label: const Text('Coffee Visit', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
