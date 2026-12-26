import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/adapters/provider_adapters.dart';
import 'package:connecthub/core/security/consent_and_audit_service.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/social_suite/data/models/social_suite_models.dart';

/// Live Audio Rooms, Industry AMAs, Video Webinars & Drop-In Voice Channels.
/// Uses LiveMediaProviderAdapter (clearly badged Test Mode when LiveKit/Daily keys are unset).
class AudioRoomsView extends StatefulWidget {
  final UserModel currentUser;

  const AudioRoomsView({super.key, required this.currentUser});

  @override
  State<AudioRoomsView> createState() => _AudioRoomsViewState();
}

class _AudioRoomsViewState extends State<AudioRoomsView> {
  CollectionReference<Map<String, dynamic>> get _ref =>
      FirebaseFirestore.instance.collection('audio_rooms');

  Future<void> _createRoomSheet() async {
    final titleCtrl = TextEditingController();
    final topicCtrl = TextEditingController(text: 'Career Q&A');
    final replayCtrl = TextEditingController();
    String mode = 'audio_ama';
    bool recording = false;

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
                Text('Start Live Audio Room / Webinar',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: mode,
                  decoration: const InputDecoration(labelText: 'Session Format'),
                  items: const [
                    DropdownMenuItem(value: 'audio_ama', child: Text('Live Audio Room / AMA')),
                    DropdownMenuItem(value: 'video_webinar', child: Text('Live Video Webinar & Replay')),
                    DropdownMenuItem(value: 'drop_in_voice', child: Text('Drop-In Co-Working Voice Channel')),
                  ],
                  onChanged: (v) => setSheetState(() => mode = v ?? mode),
                ),
                const SizedBox(height: 8),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Room / Webinar Title')),
                const SizedBox(height: 8),
                TextField(controller: topicCtrl, decoration: const InputDecoration(labelText: 'Topic')),
                const SizedBox(height: 8),
                TextField(
                  controller: replayCtrl,
                  decoration: const InputDecoration(labelText: 'Replay Video URL (optional)'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: recording,
                  title: Text('Enable Recording (requires participant consent)',
                      style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13)),
                  onChanged: (v) => setSheetState(() => recording = v),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final room = AudioRoomModel(
                      id: '',
                      hostUid: widget.currentUser.uid,
                      hostName: widget.currentUser.name,
                      title: titleCtrl.text.trim(),
                      topic: topicCtrl.text.trim(),
                      mode: mode,
                      recordingEnabled: recording,
                      participantUids: [widget.currentUser.uid],
                      replayUrl: replayCtrl.text.trim(),
                    );
                    await _ref.add(room.toMap());
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Launch Room', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _joinRoom(AudioRoomModel room) async {
    if (room.recordingEnabled) {
      final consented = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Recording Consent Required'),
          content: const Text(
            'This room has recording enabled. Do you explicitly consent to joining while audio/video may be recorded?',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Decline')),
            ElevatedButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('I Consent & Join')),
          ],
        ),
      );
      if (consented != true) return;
      await ConsentAndAuditService.recordConsent(
        userId: widget.currentUser.uid,
        scope: 'audio_recording',
        granted: true,
        summary: 'Consented to join recorded room ${room.title}',
      );
    }

    await _ref.doc(room.id).update({
      'participantUids': FieldValue.arrayUnion([widget.currentUser.uid]),
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Joined "${room.title}" (${ProviderAdapterRegistry.liveMedia.badgeLabel})')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final adapter = ProviderAdapterRegistry.liveMedia;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Audio Rooms & Webinars', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Create Room',
            onPressed: _createRoomSheet,
            icon: Icon(Icons.add_call, color: kPortfolioAccent),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: Colors.amber, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${adapter.name}: ${adapter.badgeLabel}. Presence, consent & replays persist in Firestore; add ${adapter.envVarHint} for live WebRTC media.',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _ref.orderBy('createdAt', descending: true).limit(30).snapshots(),
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final rooms = (snap.data?.docs ?? [])
                  .map((d) => AudioRoomModel.fromMap(d.data(), d.id))
                  .toList();
              if (rooms.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ElevatedButton.icon(
                      onPressed: _createRoomSheet,
                      icon: const Icon(Icons.mic_rounded),
                      label: const Text('Start First Audio Room or Webinar'),
                    ),
                  ),
                );
              }
              return Column(
                children: rooms.map((r) {
                  final joined = r.participantUids.contains(widget.currentUser.uid);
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
                              child: Text(r.title,
                                  style: TextStyle(
                                      color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981).withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(r.isLive ? 'LIVE' : 'REPLAY',
                                  style: const TextStyle(
                                      color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 11)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Host: ${r.hostName} · ${r.topic} · ${r.participantUids.length} present${r.recordingEnabled ? ' · Recorded' : ''}',
                          style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPortfolioAccent,
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () => _joinRoom(r),
                              icon: const Icon(Icons.headphones_rounded, size: 16),
                              label: Text(joined ? 'In Room' : 'Join Room',
                                  style: const TextStyle(fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(width: 8),
                            if (r.hostUid == widget.currentUser.uid && r.isLive)
                              OutlinedButton(
                                onPressed: () => _ref.doc(r.id).update({'isLive': false}),
                                child: const Text('End Live'),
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
    );
  }
}
