import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/priority_dm/data/models/priority_dm_model.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Topmate-style Priority DM & Async Critique Inbox (text or Loom video replies).
class PriorityDmView extends StatefulWidget {
  final UserModel user;
  final bool isCurrentUser;

  const PriorityDmView({
    super.key,
    required this.user,
    required this.isCurrentUser,
  });

  @override
  State<PriorityDmView> createState() => _PriorityDmViewState();
}

class _PriorityDmViewState extends State<PriorityDmView> {
  CollectionReference<Map<String, dynamic>> get _ref => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('priority_dms');

  Future<void> _sendPriorityDmSheet() async {
    const categories = ['Resume Review', 'Portfolio Audit', 'Code / PR Review', 'Career Q&A'];
    String category = categories.first;
    final questionCtrl = TextEditingController();
    final linkCtrl = TextEditingController();
    final tipCtrl = TextEditingController(text: '25');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('New Priority DM / Async Review',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Review Type'),
                  items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setSheetState(() => category = v ?? category),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: questionCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Your Question or Context'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: linkCtrl,
                  decoration: const InputDecoration(labelText: 'Resume / Portfolio / Repo URL (optional)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: tipCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Priority Budget (USD)'),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (questionCtrl.text.trim().isEmpty) return;
                    final dm = PriorityDmModel(
                      id: '',
                      senderUid: widget.user.uid,
                      senderName: widget.user.name,
                      category: category,
                      question: questionCtrl.text.trim(),
                      attachmentUrl: linkCtrl.text.trim(),
                      offerUsd: double.tryParse(tipCtrl.text.trim()) ?? 0,
                    );
                    await _ref.add(dm.toMap());
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  icon: const Icon(Icons.bolt_rounded),
                  label: const Text('Submit Priority Request', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _replySheet(PriorityDmModel dm) async {
    final replyCtrl = TextEditingController(text: dm.replyText ?? '');
    final videoCtrl = TextEditingController(text: dm.replyVideoUrl ?? '');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Async Reply to ${dm.senderName}',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              TextField(
                controller: replyCtrl,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Written Critique / Action Items'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: videoCtrl,
                decoration: const InputDecoration(labelText: 'Loom / Async Video URL (optional)'),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPortfolioAccent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () async {
                  await _ref.doc(dm.id).update({
                    'status': 'answered',
                    'replyText': replyCtrl.text.trim(),
                    if (videoCtrl.text.trim().isNotEmpty) 'replyVideoUrl': videoCtrl.text.trim(),
                  });
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Send Async Reply', style: TextStyle(fontWeight: FontWeight.w800)),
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
        title: const Text('Priority DM Inbox', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'New Request',
            onPressed: _sendPriorityDmSheet,
            icon: Icon(Icons.add_circle_outline_rounded, color: kPortfolioAccent),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _ref.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = (snap.data?.docs ?? [])
              .map((d) => PriorityDmModel.fromMap(d.data(), d.id))
              .toList();

          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.mark_chat_unread_outlined, size: 48, color: kPortfolioTextSecondary),
                    const SizedBox(height: 12),
                    Text('No Priority DM requests yet.',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _sendPriorityDmSheet,
                      child: const Text('Create Async Review Request'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final dm = items[i];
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
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: kPortfolioAccent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(dm.category,
                              style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w700, fontSize: 11.5)),
                        ),
                        const SizedBox(width: 8),
                        if (dm.offerUsd > 0)
                          Text('\$${dm.offerUsd.toStringAsFixed(0)}',
                              style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w800)),
                        const Spacer(),
                        Text(
                          dm.isAnswered ? 'Answered' : 'Pending',
                          style: TextStyle(
                            color: dm.isAnswered ? const Color(0xFF10B981) : Colors.amber,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(dm.question, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 14)),
                    if (dm.attachmentUrl != null && dm.attachmentUrl!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text('Link: ${dm.attachmentUrl}',
                          style: TextStyle(color: kPortfolioAccent, fontSize: 12)),
                    ],
                    if (dm.replyText != null && dm.replyText!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('Reply: ${dm.replyText}',
                            style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                      ),
                    ],
                    if (widget.isCurrentUser) ...[
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: () => _replySheet(dm),
                          icon: const Icon(Icons.reply_rounded, size: 16),
                          label: Text(dm.isAnswered ? 'Edit Reply' : 'Reply Async'),
                        ),
                      ),
                    ],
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
