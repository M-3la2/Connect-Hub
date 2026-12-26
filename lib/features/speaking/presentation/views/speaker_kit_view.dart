import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/speaking/data/models/speaker_talk_model.dart';

/// Sessionize / Notist-style Public Speaker Kit & CFP Tracker.
class SpeakerKitView extends StatefulWidget {
  final UserModel user;
  final bool isCurrentUser;

  const SpeakerKitView({
    super.key,
    required this.user,
    required this.isCurrentUser,
  });

  @override
  State<SpeakerKitView> createState() => _SpeakerKitViewState();
}

class _SpeakerKitViewState extends State<SpeakerKitView> {
  CollectionReference<Map<String, dynamic>> get _ref => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('speaker_talks');

  Future<void> _addTalkSheet() async {
    final titleCtrl = TextEditingController();
    final eventCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: 'Q1 2027');
    final abstractCtrl = TextEditingController();
    final slidesCtrl = TextEditingController();
    final videoCtrl = TextEditingController();
    String status = 'Submitted';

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
                Text('Add Talk / CFP Submission',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Talk Title')),
                const SizedBox(height: 8),
                TextField(controller: eventCtrl, decoration: const InputDecoration(labelText: 'Conference / Meetup')),
                const SizedBox(height: 8),
                TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Date / Quarter')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'CFP Status'),
                  items: SpeakerTalkModel.stages.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setSheetState(() => status = v ?? status),
                ),
                const SizedBox(height: 8),
                TextField(controller: abstractCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Abstract')),
                const SizedBox(height: 8),
                TextField(controller: slidesCtrl, decoration: const InputDecoration(labelText: 'Slides URL (optional)')),
                const SizedBox(height: 8),
                TextField(controller: videoCtrl, decoration: const InputDecoration(labelText: 'Video Recording URL (optional)')),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final talk = SpeakerTalkModel(
                      id: '',
                      title: titleCtrl.text.trim(),
                      eventName: eventCtrl.text.trim().isEmpty ? 'Community Meetup' : eventCtrl.text.trim(),
                      eventDateLabel: dateCtrl.text.trim(),
                      cfpStatus: status,
                      abstractText: abstractCtrl.text.trim(),
                      slidesUrl: slidesCtrl.text.trim(),
                      videoUrl: videoCtrl.text.trim(),
                    );
                    await _ref.add(talk.toMap());
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Save Talk', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bioText = widget.user.about?.trim().isNotEmpty == true
        ? widget.user.about!.trim()
        : (widget.user.bio?.trim().isNotEmpty == true
            ? widget.user.bio!.trim()
            : '${widget.user.name} — ${widget.user.headline ?? 'Tech Speaker & Engineer'}');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Speaker Kit & CFPs', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (widget.isCurrentUser)
            IconButton(
              tooltip: 'Add Talk',
              onPressed: _addTalkSheet,
              icon: Icon(Icons.add_circle_outline_rounded, color: kPortfolioAccent),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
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
                    Text('Organizer Speaker Bio',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: bioText));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Speaker bio copied for CFPs!')),
                        );
                      },
                      icon: Icon(Icons.copy_rounded, size: 15, color: kPortfolioAccent),
                      label: Text('Copy Bio', style: TextStyle(color: kPortfolioAccent)),
                    ),
                  ],
                ),
                Text(bioText, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _ref.orderBy('createdAt', descending: true).snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final talks = (snap.data?.docs ?? [])
                  .map((d) => SpeakerTalkModel.fromMap(d.data(), d.id))
                  .toList();

              if (talks.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text('No talks or CFPs tracked yet.',
                        style: TextStyle(color: kPortfolioTextSecondary)),
                  ),
                );
              }

              return Column(
                children: talks.map((t) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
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
                              child: Text(t.title,
                                  style: TextStyle(
                                      color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: kPortfolioAccent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(t.cfpStatus,
                                  style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 11)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${t.eventName} · ${t.eventDateLabel}',
                            style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
                        if (t.abstractText.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(t.abstractText, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                        ],
                        if (widget.isCurrentUser && t.cfpStatus != 'Delivered') ...[
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: () => _ref.doc(t.id).update({'cfpStatus': t.nextCfpStatus}),
                            child: Text('Move to ${t.nextCfpStatus}'),
                          ),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
