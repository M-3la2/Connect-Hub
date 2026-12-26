import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/milestones/data/models/milestone_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Build-in-Public Milestone Feed (inspired by Indie Hackers).
class MilestonesFeedView extends StatefulWidget {
  final UserModel currentUser;

  const MilestonesFeedView({super.key, required this.currentUser});

  @override
  State<MilestonesFeedView> createState() => _MilestonesFeedViewState();
}

class _MilestonesFeedViewState extends State<MilestonesFeedView> {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('builder_milestones');

  Future<void> _showPostMilestoneModal() async {
    final titleCtrl = TextEditingController();
    final metricCtrl = TextEditingController();
    final storyCtrl = TextEditingController();
    String category = 'MVP Shipped';
    bool posting = false;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Share a Build-in-Public Milestone', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['MVP Shipped', 'First User', 'Revenue', 'Open Source']
                    .map((c) => ChoiceChip(
                          label: Text(c),
                          selected: c == category,
                          onSelected: (_) => setModalState(() => category = c),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 10),
              TextField(controller: titleCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Milestone Headline (e.g. Launched ConnectHub v1!)')),
              const SizedBox(height: 8),
              TextField(controller: metricCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Metric Highlight (e.g. 500 Users, \$1k MRR, 100 Stars)')),
              const SizedBox(height: 8),
              TextField(controller: storyCtrl, maxLines: 3, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('What worked & what you learned')),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: posting
                      ? null
                      : () async {
                          if (titleCtrl.text.trim().isEmpty) return;
                          setModalState(() => posting = true);
                          final m = BuilderMilestoneModel(
                            id: '',
                            authorUid: widget.currentUser.uid,
                            authorName: widget.currentUser.name,
                            category: category,
                            title: titleCtrl.text,
                            metricHighlight: metricCtrl.text,
                            story: storyCtrl.text,
                          );
                          await _col.add(m.toMap());
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(posting ? 'Posting...' : 'Publish Milestone', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: kPortfolioTextMuted, fontSize: 12.5),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Build-in-Public Milestones', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showPostMilestoneModal,
        icon: const Icon(Icons.flag_rounded, size: 18),
        label: const Text('Log Milestone', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _col.orderBy('createdAt', descending: true).limit(50).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? const [];
          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  'No build-in-public milestones yet.\nLog your first launch, user milestone, or revenue win!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                ),
              ),
            );
          }

          final items = docs.map(BuilderMilestoneModel.fromDoc).toList();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final m = items[index];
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: kPortfolioAccent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(m.category, style: TextStyle(color: kPortfolioAccent, fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                        const Spacer(),
                        if (m.metricHighlight.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(m.metricHighlight, style: const TextStyle(color: Color(0xFF10B981), fontSize: 11.5, fontWeight: FontWeight.w800)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(m.title, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15.5)),
                    Text('by ${m.authorName}', style: TextStyle(color: kPortfolioTextMuted, fontSize: 12)),
                    if (m.story.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(m.story, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13, height: 1.45)),
                    ],
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _col.doc(m.id).update({'cheerCount': FieldValue.increment(1)}),
                        icon: const Icon(Icons.celebration_rounded, size: 16),
                        label: Text('Cheer (${m.cheerCount})'),
                      ),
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
