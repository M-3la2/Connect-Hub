import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/bounties/data/models/bounty_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Paid Open-Source Micro-Bounties board (inspired by Algora.io).
class BountiesView extends StatefulWidget {
  final UserModel currentUser;

  const BountiesView({super.key, required this.currentUser});

  @override
  State<BountiesView> createState() => _BountiesViewState();
}

class _BountiesViewState extends State<BountiesView> {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('bounties');

  Future<void> _showCreateBountyModal() async {
    final orgCtrl = TextEditingController();
    final titleCtrl = TextEditingController();
    final rewardCtrl = TextEditingController(text: '250');
    final issueCtrl = TextEditingController();
    final tagsCtrl = TextEditingController(text: 'Flutter, Firebase');
    final descCtrl = TextEditingController();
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
              Text(
                'Post an Open-Source Bounty',
                style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(controller: orgCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Project / Org Name')),
              const SizedBox(height: 8),
              TextField(controller: titleCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Issue / Feature Title')),
              const SizedBox(height: 8),
              TextField(controller: rewardCtrl, keyboardType: TextInputType.number, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Reward (USD)')),
              const SizedBox(height: 8),
              TextField(controller: issueCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('GitHub Issue URL (optional)')),
              const SizedBox(height: 8),
              TextField(controller: tagsCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Tags (comma-separated)')),
              const SizedBox(height: 8),
              TextField(controller: descCtrl, maxLines: 3, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Acceptance criteria')),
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
                          final bounty = BountyModel(
                            id: '',
                            creatorUid: widget.currentUser.uid,
                            orgName: orgCtrl.text.trim().isEmpty ? widget.currentUser.name : orgCtrl.text,
                            title: titleCtrl.text,
                            description: descCtrl.text,
                            rewardUsd: int.tryParse(rewardCtrl.text.trim()) ?? 100,
                            issueUrl: issueCtrl.text,
                            tags: tagsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
                          );
                          await _col.add(bounty.toMap());
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(posting ? 'Posting...' : 'Publish Bounty', style: const TextStyle(fontWeight: FontWeight.w700)),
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
        title: const Text('Open-Source Bounties', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showCreateBountyModal,
        icon: const Icon(Icons.monetization_on_outlined, size: 18),
        label: const Text('Post Bounty', style: TextStyle(fontWeight: FontWeight.w700)),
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
                  'No open bounties yet.\nPost a scoped GitHub issue with a cash reward to attract top builders!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                ),
              ),
            );
          }

          final bounties = docs.map(BountyModel.fromDoc).toList();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: bounties.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final b = bounties[index];
              final claimed = b.hasClaimed(widget.currentUser.uid);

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
                        Expanded(
                          child: Text(b.orgName, style: TextStyle(color: kPortfolioTextMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4)),
                          ),
                          child: Text(
                            '\$${b.rewardUsd} Bounty',
                            style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(b.title, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15.5)),
                    if (b.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(b.description, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (b.issueUrl != null && b.issueUrl!.isNotEmpty)
                          TextButton.icon(
                            onPressed: () => launchUrl(Uri.parse(b.issueUrl!), mode: LaunchMode.externalApplication),
                            icon: const Icon(Icons.open_in_new_rounded, size: 15),
                            label: const Text('GitHub Issue'),
                          ),
                        const Spacer(),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: claimed ? AppColors.surfaceVariant : kPortfolioAccent,
                            foregroundColor: claimed
                                ? kPortfolioTextSecondary
                                : (AppColors.isDark ? const Color(0xFF141210) : Colors.white),
                          ),
                          onPressed: () => _col.doc(b.id).update({
                            'claimantUids': claimed
                                ? FieldValue.arrayRemove([widget.currentUser.uid])
                                : FieldValue.arrayUnion([widget.currentUser.uid]),
                          }),
                          child: Text(claimed ? 'Claimed' : 'Claim Bounty'),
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
