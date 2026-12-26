import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/lounge/data/models/company_lounge_post_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Verified Anonymous Company Lounge (inspired by TeamBlind).
class CompanyLoungeView extends StatefulWidget {
  final UserModel currentUser;

  const CompanyLoungeView({super.key, required this.currentUser});

  @override
  State<CompanyLoungeView> createState() => _CompanyLoungeViewState();
}

class _CompanyLoungeViewState extends State<CompanyLoungeView> {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('company_lounge_posts');

  Future<void> _showPostModal() async {
    if (!widget.currentUser.isWorkVerified ||
        (widget.currentUser.verifiedWorkDomain?.isEmpty ?? true)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verify your work email in Verification & Endorsements first to post anonymously!'),
        ),
      );
      return;
    }

    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    String topic = 'Interview Loop';
    bool posting = false;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
              Text(
                'Post Anonymously as @${widget.currentUser.verifiedWorkDomain}',
                style: TextStyle(color: kPortfolioTextPrimary, fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['Interview Loop', 'Culture', 'Compensation', 'AMA']
                    .map((t) => ChoiceChip(
                          label: Text(t),
                          selected: t == topic,
                          onSelected: (_) => setModalState(() => topic = t),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                style: TextStyle(color: kPortfolioTextPrimary),
                decoration: InputDecoration(
                  hintText: 'Title (e.g. Senior Flutter interview loop breakdown)',
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: bodyCtrl,
                maxLines: 4,
                style: TextStyle(color: kPortfolioTextPrimary),
                decoration: InputDecoration(
                  hintText: 'Share candid, helpful insights (your name is never shown)...',
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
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
                          if (titleCtrl.text.trim().isEmpty || bodyCtrl.text.trim().isEmpty) return;
                          setModalState(() => posting = true);
                          final post = CompanyLoungePostModel(
                            id: '',
                            authorUid: widget.currentUser.uid,
                            verifiedDomain: widget.currentUser.verifiedWorkDomain!,
                            topic: topic,
                            title: titleCtrl.text,
                            body: bodyCtrl.text,
                          );
                          await _col.add(post.toMap());
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(posting ? 'Posting...' : 'Post Anonymously', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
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
        title: const Text('Verified Company Lounge', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showPostModal,
        icon: const Icon(Icons.shield_outlined, size: 18),
        label: const Text('Anonymous Post', style: TextStyle(fontWeight: FontWeight.w700)),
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
                  'No anonymous workplace insights yet.\nVerified employees can share candid interview loops & culture tips tagged only by @company.com.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                ),
              ),
            );
          }

          final posts = docs.map(CompanyLoungePostModel.fromDoc).toList();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: posts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final post = posts[index];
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
                        const Icon(Icons.verified_rounded, size: 15, color: Color(0xFF10B981)),
                        const SizedBox(width: 5),
                        Text(
                          'Anonymous @${post.verifiedDomain}',
                          style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                        const Spacer(),
                        Text(post.topic, style: TextStyle(color: kPortfolioAccent, fontSize: 11.5, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(post.title, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15.5)),
                    const SizedBox(height: 6),
                    Text(post.body, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13.5, height: 1.45)),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => _col.doc(post.id).update({'helpfulCount': FieldValue.increment(1)}),
                        icon: const Icon(Icons.thumb_up_alt_outlined, size: 15),
                        label: Text('Helpful (${post.helpfulCount})'),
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
