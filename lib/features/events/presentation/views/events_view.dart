import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:qr/qr.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/events/data/models/tech_event_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Tech Events & Meetups Hub with 1-Tap RSVP and QR Check-in Pass (inspired by Luma).
class EventsView extends StatefulWidget {
  final UserModel currentUser;

  const EventsView({super.key, required this.currentUser});

  @override
  State<EventsView> createState() => _EventsViewState();
}

class _EventsViewState extends State<EventsView> {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('tech_events');

  Future<void> _showCreateEventModal() async {
    final titleCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: 'Sat, Dec 28 • 7:00 PM');
    final locCtrl = TextEditingController(text: 'Online • Google Meet');
    final descCtrl = TextEditingController();
    bool isOnline = true;
    bool creating = false;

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
              Text('Host a Tech Event / Demo Day', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              TextField(controller: titleCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Event Title')),
              const SizedBox(height: 8),
              TextField(controller: dateCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Date & Time')),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: TextField(controller: locCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Venue or Meeting Link'))),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Online'),
                    selected: isOnline,
                    onSelected: (v) => setModalState(() => isOnline = v),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(controller: descCtrl, maxLines: 3, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Agenda & what attendees will learn')),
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
                  onPressed: creating
                      ? null
                      : () async {
                          if (titleCtrl.text.trim().isEmpty) return;
                          setModalState(() => creating = true);
                          final event = TechEventModel(
                            id: '',
                            hostUid: widget.currentUser.uid,
                            hostName: widget.currentUser.name,
                            title: titleCtrl.text,
                            description: descCtrl.text,
                            dateLabel: dateCtrl.text,
                            locationOrLink: locCtrl.text,
                            isOnline: isOnline,
                            attendeeIds: [widget.currentUser.uid],
                          );
                          await _col.add(event.toMap());
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(creating ? 'Publishing...' : 'Publish Event', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showQrTicket(TechEventModel event) {
    final code = event.ticketCodeFor(widget.currentUser.uid);
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Your Event Pass', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(event.title, textAlign: TextAlign.center, style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w700)),
              Text(event.dateLabel, style: TextStyle(color: kPortfolioTextMuted, fontSize: 12)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: SizedBox(
                  width: 150,
                  height: 150,
                  child: CustomPaint(painter: _TicketQrPainter(data: code)),
                ),
              ),
              const SizedBox(height: 12),
              Text(code, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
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
        title: const Text('Tech Events & Meetups', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showCreateEventModal,
        icon: const Icon(Icons.event_available_rounded, size: 18),
        label: const Text('Host Event', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _col.orderBy('createdAt', descending: true).limit(40).snapshots(),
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
                  'No upcoming tech events yet.\nHost a workshop, demo day, or meetup with instant QR check-in passes!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                ),
              ),
            );
          }

          final events = docs.map(TechEventModel.fromDoc).toList();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: events.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final e = events[index];
              final going = e.isAttending(widget.currentUser.uid);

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
                        Text(e.dateLabel, style: TextStyle(color: kPortfolioAccent, fontSize: 12, fontWeight: FontWeight.w700)),
                        const Spacer(),
                        Text('${e.attendeeIds.length} going', style: TextStyle(color: kPortfolioTextMuted, fontSize: 11.5)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(e.title, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15.5)),
                    Text('${e.locationOrLink} • Hosted by ${e.hostName}', style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                    if (e.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(e.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (going)
                          OutlinedButton.icon(
                            onPressed: () => _showQrTicket(e),
                            icon: const Icon(Icons.qr_code_rounded, size: 16),
                            label: const Text('QR Pass'),
                          ),
                        const Spacer(),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: going ? AppColors.surfaceVariant : kPortfolioAccent,
                            foregroundColor: going
                                ? kPortfolioTextSecondary
                                : (AppColors.isDark ? const Color(0xFF141210) : Colors.white),
                          ),
                          onPressed: () => _col.doc(e.id).update({
                            'attendeeIds': going
                                ? FieldValue.arrayRemove([widget.currentUser.uid])
                                : FieldValue.arrayUnion([widget.currentUser.uid]),
                          }),
                          child: Text(going ? 'Going ✓' : '1-Tap RSVP'),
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

class _TicketQrPainter extends CustomPainter {
  final String data;
  _TicketQrPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final qr = QrImage(QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M));
    final cell = size.width / qr.moduleCount;
    final paint = Paint()..color = const Color(0xFF0F172A);
    for (int y = 0; y < qr.moduleCount; y++) {
      for (int x = 0; x < qr.moduleCount; x++) {
        if (qr.isDark(y, x)) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell + 0.3, cell + 0.3), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TicketQrPainter old) => old.data != data;
}
