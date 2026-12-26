import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connecthub/core/config/portfolio_config.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/scheduling/data/models/booking_event_type_model.dart';

/// Cal.com-style Booking Links & Event Types Scheduler.
class BookingSchedulerView extends StatefulWidget {
  final UserModel user;
  final bool isCurrentUser;

  const BookingSchedulerView({
    super.key,
    required this.user,
    required this.isCurrentUser,
  });

  @override
  State<BookingSchedulerView> createState() => _BookingSchedulerViewState();
}

class _BookingSchedulerViewState extends State<BookingSchedulerView> {
  CollectionReference<Map<String, dynamic>> get _eventsRef => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('booking_event_types');

  CollectionReference<Map<String, dynamic>> get _bookingsRef => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('booking_requests');

  String get _handle => (widget.user.username?.trim().isNotEmpty == true)
      ? widget.user.username!.trim()
      : widget.user.uid;

  Future<void> _createEventTypeSheet() async {
    final titleCtrl = TextEditingController(text: '30m Architecture Discovery');
    final descCtrl = TextEditingController(text: 'Discuss your product scope, tech stack, and roadmap.');
    final windowCtrl = TextEditingController(text: 'Mon–Thu · 16:00–20:00 UTC');
    final priceCtrl = TextEditingController(text: '0');
    int duration = 30;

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
                Text('New Booking Event Type',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Event Title')),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  initialValue: duration,
                  decoration: const InputDecoration(labelText: 'Duration'),
                  items: const [15, 30, 45, 60]
                      .map((m) => DropdownMenuItem(value: m, child: Text('$m minutes')))
                      .toList(),
                  onChanged: (v) => setSheetState(() => duration = v ?? 30),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Price in USD (0 for Free)'),
                ),
                const SizedBox(height: 8),
                TextField(controller: windowCtrl, decoration: const InputDecoration(labelText: 'Availability Window')),
                const SizedBox(height: 8),
                TextField(controller: descCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    final model = BookingEventTypeModel(
                      id: '',
                      slug: BookingEventTypeModel.slugify(title),
                      title: title,
                      description: descCtrl.text.trim(),
                      durationMinutes: duration,
                      priceUsd: double.tryParse(priceCtrl.text.trim()) ?? 0,
                      availabilityWindow: windowCtrl.text.trim(),
                    );
                    await _eventsRef.add(model.toMap());
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  icon: const Icon(Icons.event_available_rounded),
                  label: const Text('Create Booking Link', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _bookSlotSheet(BookingEventTypeModel eventType) async {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    const slots = [
      'Tomorrow · 16:00 UTC',
      'Tomorrow · 18:30 UTC',
      'In 2 Days · 17:00 UTC',
      'Next Monday · 15:00 UTC',
    ];
    String chosenSlot = slots.first;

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
                Text('Book: ${eventType.title}',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: slots.map((s) {
                    return ChoiceChip(
                      label: Text(s),
                      selected: chosenSlot == s,
                      onSelected: (_) => setSheetState(() => chosenSlot = s),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Your Name')),
                const SizedBox(height: 8),
                TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Your Email')),
                const SizedBox(height: 8),
                TextField(controller: noteCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Agenda / Notes')),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty || emailCtrl.text.trim().isEmpty) return;
                    await _bookingsRef.add({
                      'eventTypeId': eventType.id,
                      'eventTitle': eventType.title,
                      'durationMinutes': eventType.durationMinutes,
                      'slot': chosenSlot,
                      'guestName': nameCtrl.text.trim(),
                      'guestEmail': emailCtrl.text.trim(),
                      'notes': noteCtrl.text.trim(),
                      'createdAt': FieldValue.serverTimestamp(),
                    });
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Booked "$chosenSlot" for ${eventType.title}!')),
                      );
                    }
                  },
                  child: const Text('Confirm Booking', style: TextStyle(fontWeight: FontWeight.w800)),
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Booking Links', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (widget.isCurrentUser)
            IconButton(
              tooltip: 'New Event Type',
              onPressed: _createEventTypeSheet,
              icon: Icon(Icons.add_circle_outline_rounded, color: kPortfolioAccent),
            ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _eventsRef.snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final events = (snap.data?.docs ?? [])
              .map((d) => BookingEventTypeModel.fromMap(d.data(), d.id))
              .toList();

          if (events.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_month_rounded, size: 48, color: kPortfolioTextSecondary),
                    const SizedBox(height: 12),
                    Text('No booking links created yet.',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                    if (widget.isCurrentUser) ...[
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _createEventTypeSheet,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create 15m / 30m Booking Link'),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: events.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final e = events[i];
              final url = e.bookingUrl(PortfolioConfig.baseUrl, _handle);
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
                          child: Text(e.title,
                              style: TextStyle(
                                  color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15.5)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: kPortfolioAccent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('${e.durationMinutes}m · ${e.formattedPrice}',
                              style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 12)),
                        ),
                      ],
                    ),
                    if (e.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(e.description, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                    ],
                    const SizedBox(height: 8),
                    Text(e.availabilityWindow,
                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: url));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Booking link copied!')),
                            );
                          },
                          icon: const Icon(Icons.link_rounded, size: 16),
                          label: const Text('Copy Link'),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPortfolioAccent,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: () => _bookSlotSheet(e),
                          child: const Text('Pick Slot', style: TextStyle(fontWeight: FontWeight.w800)),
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
