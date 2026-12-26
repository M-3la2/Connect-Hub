import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/mentorship/data/models/mentor_profile_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// ADPList-style 1:1 Mentorship Marketplace with 30-min session booking,
/// impact minutes leaderboard, and verified post-session reviews.
class MentorshipView extends StatefulWidget {
  final UserModel currentUser;

  const MentorshipView({super.key, required this.currentUser});

  @override
  State<MentorshipView> createState() => _MentorshipViewState();
}

class _MentorshipViewState extends State<MentorshipView> {
  static const List<String> _topics = [
    'All',
    'Portfolio Review',
    'System Design',
    'AI Workflows',
    'Career Pivot',
    'Mock Interview',
  ];

  String _selectedTopic = 'All';

  CollectionReference<Map<String, dynamic>> get _mentorsRef =>
      FirebaseFirestore.instance.collection('mentors');

  Future<void> _openBecomeMentorDialog() async {
    final roleCtrl = TextEditingController(text: widget.currentUser.headline ?? 'Senior Engineer');
    final companyCtrl = TextEditingController(text: widget.currentUser.verifiedWorkDomain ?? 'Independent');
    final bioCtrl = TextEditingController(text: widget.currentUser.bio ?? '');
    final slotCtrl = TextEditingController(text: 'Tue & Thu 18:00–20:00 UTC');
    final chosenTopics = <String>{'Portfolio Review', 'Mock Interview'};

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
                Text(
                  'Become a 1:1 Mentor',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Offer free 30-minute mentorship sessions and grow your Impact Minutes.',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: roleCtrl,
                  decoration: const InputDecoration(labelText: 'Role / Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: companyCtrl,
                  decoration: const InputDecoration(labelText: 'Company / Org'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: slotCtrl,
                  decoration: const InputDecoration(labelText: 'Weekly Availability Window'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bioCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'How can you help mentees?'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: _topics.where((t) => t != 'All').map((topic) {
                    final selected = chosenTopics.contains(topic);
                    return FilterChip(
                      label: Text(topic),
                      selected: selected,
                      onSelected: (v) {
                        setSheetState(() {
                          if (v) {
                            chosenTopics.add(topic);
                          } else if (chosenTopics.length > 1) {
                            chosenTopics.remove(topic);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    final doc = MentorProfileModel(
                      uid: widget.currentUser.uid,
                      name: widget.currentUser.name,
                      roleTitle: roleCtrl.text.trim().isEmpty ? 'Mentor' : roleCtrl.text.trim(),
                      company: companyCtrl.text.trim().isEmpty ? 'Independent' : companyCtrl.text.trim(),
                      topics: chosenTopics.toList(),
                      bio: bioCtrl.text.trim(),
                      availabilityNote: slotCtrl.text.trim(),
                    );
                    await _mentorsRef.doc(widget.currentUser.uid).set(doc.toMap(), SetOptions(merge: true));
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mentor profile published!')),
                      );
                    }
                  },
                  icon: const Icon(Icons.volunteer_activism_rounded),
                  label: const Text('Publish Mentor Profile', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openBookSessionDialog(MentorProfileModel mentor) async {
    String topic = mentor.topics.isNotEmpty ? mentor.topics.first : 'Portfolio Review';
    final slotCtrl = TextEditingController(text: mentor.availabilityNote ?? 'Next Tuesday 18:00 UTC');
    int stars = 5;
    final reviewCtrl = TextEditingController();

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
                Text(
                  'Book 30-min with ${mentor.name}',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: topic,
                  decoration: const InputDecoration(labelText: 'Session Topic'),
                  items: (mentor.topics.isEmpty ? ['Portfolio Review'] : mentor.topics)
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setSheetState(() => topic = v ?? topic),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: slotCtrl,
                  decoration: const InputDecoration(labelText: 'Preferred Time Slot'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: reviewCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Session Goal / Optional Review Note',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text('Quick Rating:', style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                    const SizedBox(width: 8),
                    ...List.generate(5, (i) {
                      final starNum = i + 1;
                      return IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        onPressed: () => setSheetState(() => stars = starNum),
                        icon: Icon(
                          starNum <= stars ? Icons.star_rounded : Icons.star_border_rounded,
                          color: const Color(0xFFF59E0B),
                          size: 22,
                        ),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    final booking = MentorSessionBooking(
                      id: '',
                      mentorUid: mentor.uid,
                      menteeUid: widget.currentUser.uid,
                      menteeName: widget.currentUser.name,
                      topic: topic,
                      preferredSlot: slotCtrl.text.trim(),
                      durationMinutes: mentor.sessionMinutes,
                      rating: stars,
                      reviewText: reviewCtrl.text.trim().isEmpty ? null : reviewCtrl.text.trim(),
                    );
                    await _mentorsRef.doc(mentor.uid).collection('sessions').add(booking.toMap());
                    await _mentorsRef.doc(mentor.uid).update({
                      'totalImpactMinutes': FieldValue.increment(mentor.sessionMinutes),
                      'completedSessions': FieldValue.increment(1),
                      'reviewCount': FieldValue.increment(1),
                      'averageRating': mentor.nextAverageRating(stars),
                    });
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Booked 30-min session with ${mentor.name}!')),
                      );
                    }
                  },
                  icon: const Icon(Icons.calendar_today_rounded, size: 17),
                  label: const Text('Confirm 30-Min Booking', style: TextStyle(fontWeight: FontWeight.w800)),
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
        title: const Text('1:1 Mentorship', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          TextButton.icon(
            onPressed: _openBecomeMentorDialog,
            icon: Icon(Icons.add_circle_outline_rounded, color: kPortfolioAccent, size: 18),
            label: Text('Be a Mentor', style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: _topics.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final topic = _topics[i];
                final active = _selectedTopic == topic;
                return ChoiceChip(
                  label: Text(topic),
                  selected: active,
                  onSelected: (_) => setState(() => _selectedTopic = topic),
                );
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _mentorsRef.orderBy('totalImpactMinutes', descending: true).limit(40).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final all = (snapshot.data?.docs ?? [])
                    .map((d) => MentorProfileModel.fromMap(d.data(), d.id))
                    .toList();
                final filtered = _selectedTopic == 'All'
                    ? all
                    : all.where((m) => m.topics.contains(_selectedTopic)).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.groups_2_outlined, size: 46, color: kPortfolioTextSecondary),
                          const SizedBox(height: 12),
                          Text(
                            'No mentors listed for "$_selectedTopic" yet.',
                            style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _openBecomeMentorDialog,
                            child: const Text('List Yourself as a Mentor'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final m = filtered[i];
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
                              CircleAvatar(
                                backgroundColor: kPortfolioAccent.withValues(alpha: 0.16),
                                child: Text(
                                  m.name.isNotEmpty ? m.name[0].toUpperCase() : 'M',
                                  style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m.name,
                                      style: TextStyle(
                                        color: kPortfolioTextPrimary,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                    Text(
                                      '${m.roleTitle} @ ${m.company}',
                                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF10B981).withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${m.totalImpactMinutes} min',
                                  style: const TextStyle(
                                    color: Color(0xFF10B981),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (m.bio.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(m.bio, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                          ],
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: m.topics
                                .map((t) => Chip(
                                      label: Text(t, style: const TextStyle(fontSize: 11.5)),
                                      visualDensity: VisualDensity.compact,
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 17),
                              const SizedBox(width: 4),
                              Text(
                                '${m.averageRating.toStringAsFixed(1)} (${m.reviewCount})',
                                style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 12.5),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '${m.completedSessions} sessions',
                                style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12),
                              ),
                              const Spacer(),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kPortfolioAccent,
                                  foregroundColor: Colors.black,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                ),
                                onPressed: () => _openBookSessionDialog(m),
                                child: Text('Book ${m.sessionMinutes}m', style: const TextStyle(fontWeight: FontWeight.w800)),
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
          ),
        ],
      ),
    );
  }
}
