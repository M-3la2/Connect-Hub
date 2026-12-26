import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/testimonials/data/models/project_testimonial_model.dart';

/// Contra-style Verified Project Testimonials manager & public showcase.
class TestimonialsView extends StatefulWidget {
  final UserModel user;
  final bool isCurrentUser;

  const TestimonialsView({
    super.key,
    required this.user,
    required this.isCurrentUser,
  });

  @override
  State<TestimonialsView> createState() => _TestimonialsViewState();
}

class _TestimonialsViewState extends State<TestimonialsView> {
  CollectionReference<Map<String, dynamic>> get _ref => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('project_testimonials');

  Future<void> _addTestimonialDialog() async {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController(text: 'Product Lead');
    final companyCtrl = TextEditingController();
    final projectCtrl = TextEditingController();
    final quoteCtrl = TextEditingController();
    String outcome = 'Shipped Ahead of Schedule';
    int rating = 5;

    const outcomes = [
      'Shipped Ahead of Schedule',
      'Boosted Conversion +30%',
      'Zero-Downtime Launch',
      'Clean Architecture',
      'Repeat Client',
    ];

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
                  'Add Verified Project Testimonial',
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Client / Teammate Name')),
                const SizedBox(height: 8),
                TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Role')),
                const SizedBox(height: 8),
                TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Company')),
                const SizedBox(height: 8),
                TextField(controller: projectCtrl, decoration: const InputDecoration(labelText: 'Linked Project Name')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: outcome,
                  decoration: const InputDecoration(labelText: 'Outcome Badge'),
                  items: outcomes.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                  onChanged: (v) => setSheetState(() => outcome = v ?? outcome),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: quoteCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Testimonial Quote'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text('Rating:', style: TextStyle(color: kPortfolioTextSecondary)),
                    const SizedBox(width: 8),
                    ...List.generate(5, (i) {
                      final n = i + 1;
                      return IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        onPressed: () => setSheetState(() => rating = n),
                        icon: Icon(
                          n <= rating ? Icons.star_rounded : Icons.star_border_rounded,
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
                    if (nameCtrl.text.trim().isEmpty || quoteCtrl.text.trim().isEmpty) return;
                    final model = ProjectTestimonialModel(
                      id: '',
                      clientName: nameCtrl.text.trim(),
                      clientRole: roleCtrl.text.trim(),
                      clientCompany: companyCtrl.text.trim(),
                      projectTitle: projectCtrl.text.trim().isEmpty ? 'Featured Project' : projectCtrl.text.trim(),
                      quote: quoteCtrl.text.trim(),
                      outcomeBadge: outcome,
                      rating: rating,
                      verified: true,
                      authorUid: widget.user.uid,
                    );
                    await _ref.add(model.toMap());
                    if (ctx.mounted) Navigator.of(ctx).pop();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Testimonial published to your portfolio!')),
                      );
                    }
                  },
                  icon: const Icon(Icons.verified_rounded, size: 17),
                  label: const Text('Publish Testimonial', style: TextStyle(fontWeight: FontWeight.w800)),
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
        title: const Text('Project Testimonials', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Add Testimonial',
            onPressed: _addTestimonialDialog,
            icon: Icon(Icons.add_comment_outlined, color: kPortfolioAccent),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _ref.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = (snap.data?.docs ?? [])
              .map((d) => ProjectTestimonialModel.fromMap(d.data(), d.id))
              .toList();

          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.format_quote_rounded, size: 48, color: kPortfolioTextSecondary),
                    const SizedBox(height: 12),
                    Text(
                      'No verified project testimonials yet.',
                      style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: _addTestimonialDialog,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add First Testimonial'),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final t = list[i];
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
                          child: Text(
                            t.projectTitle,
                            style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w700, fontSize: 11.5),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            t.outcomeBadge,
                            style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w700, fontSize: 11),
                          ),
                        ),
                        const Spacer(),
                        if (widget.isCurrentUser)
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                            onPressed: () => _ref.doc(t.id).delete(),
                            icon: Icon(Icons.delete_outline_rounded, size: 18, color: kPortfolioTextSecondary),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '"${t.quote}"',
                      style: TextStyle(
                        color: kPortfolioTextPrimary,
                        fontSize: 14,
                        height: 1.5,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.verified_rounded, size: 16, color: kPortfolioAccent),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${t.clientName} • ${t.clientRole}${t.clientCompany.isNotEmpty ? ' @ ${t.clientCompany}' : ''}',
                            style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            t.rating,
                            (_) => const Icon(Icons.star_rounded, size: 14, color: Color(0xFFF59E0B)),
                          ),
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
