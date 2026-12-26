import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/crm/data/models/crm_contact_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Clay / Dex-style Personal Career CRM with keep-in-touch cadences & notes.
class CareerCrmView extends StatefulWidget {
  final UserModel currentUser;

  const CareerCrmView({super.key, required this.currentUser});

  @override
  State<CareerCrmView> createState() => _CareerCrmViewState();
}

class _CareerCrmViewState extends State<CareerCrmView> {
  static const List<String> _tags = ['All', 'Recruiter', 'Mentor', 'Founder', 'Hiring Manager', 'Peer'];
  String _selectedTag = 'All';

  CollectionReference<Map<String, dynamic>> get _ref => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.currentUser.uid)
      .collection('career_crm');

  Future<void> _addContactSheet() async {
    final nameCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final companyCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String tag = 'Recruiter';
    int cadence = 30;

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
                Text('Add Career CRM Contact',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Contact Name')),
                const SizedBox(height: 8),
                TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Role / Title')),
                const SizedBox(height: 8),
                TextField(controller: companyCtrl, decoration: const InputDecoration(labelText: 'Company')),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: tag,
                  decoration: const InputDecoration(labelText: 'Relationship Tag'),
                  items: _tags
                      .where((t) => t != 'All')
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setSheetState(() => tag = v ?? tag),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  initialValue: cadence,
                  decoration: const InputDecoration(labelText: 'Keep-in-Touch Cadence'),
                  items: const [14, 30, 60, 90]
                      .map((d) => DropdownMenuItem(value: d, child: Text('Every $d days')))
                      .toList(),
                  onChanged: (v) => setSheetState(() => cadence = v ?? 30),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Context / Last Conversation Notes'),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final model = CrmContactModel(
                      id: '',
                      name: nameCtrl.text.trim(),
                      role: roleCtrl.text.trim(),
                      company: companyCtrl.text.trim(),
                      tag: tag,
                      cadenceDays: cadence,
                      notes: notesCtrl.text.trim(),
                      lastContactedAt: DateTime.now(),
                    );
                    await _ref.add(model.toMap());
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: const Text('Save Contact', style: TextStyle(fontWeight: FontWeight.w800)),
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
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Personal Career CRM', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'Add Contact',
            onPressed: _addContactSheet,
            icon: Icon(Icons.person_add_outlined, color: kPortfolioAccent),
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
              itemCount: _tags.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final t = _tags[i];
                return ChoiceChip(
                  label: Text(t),
                  selected: _selectedTag == t,
                  onSelected: (_) => setState(() => _selectedTag = t),
                );
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _ref.snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final all = (snap.data?.docs ?? [])
                    .map((d) => CrmContactModel.fromMap(d.data(), d.id))
                    .toList();
                final filtered = _selectedTag == 'All'
                    ? all
                    : all.where((c) => c.tag == _selectedTag).toList();
                filtered.sort((a, b) => a.nextFollowUpDate.compareTo(b.nextFollowUpDate));

                if (filtered.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.contacts_outlined, size: 46, color: kPortfolioTextSecondary),
                          const SizedBox(height: 12),
                          Text('No CRM contacts yet.',
                              style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _addContactSheet,
                            child: const Text('Add Recruiter, Mentor, or Founder'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final c = filtered[i];
                    final due = c.isDueAt(now);
                    final daysLeft = c.daysUntilDue(now);
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: due ? Colors.orangeAccent.withValues(alpha: 0.7) : AppColors.glassBorder,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(c.name,
                                    style: TextStyle(
                                        color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: (due ? Colors.orangeAccent : const Color(0xFF10B981))
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  due ? 'Follow-up Due' : 'In ${daysLeft}d',
                                  style: TextStyle(
                                    color: due ? Colors.orangeAccent : const Color(0xFF10B981),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${c.role}${c.company.isNotEmpty ? ' @ ${c.company}' : ''} · ${c.tag} · every ${c.cadenceDays}d',
                            style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                          ),
                          if (c.notes.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(c.notes, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13)),
                          ],
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              OutlinedButton.icon(
                                onPressed: () => _ref.doc(c.id).update({
                                  'lastContactedAt': Timestamp.fromDate(DateTime.now()),
                                }),
                                icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                                label: const Text('Logged Touchpoint'),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () => _ref.doc(c.id).delete(),
                                icon: Icon(Icons.delete_outline_rounded, size: 18, color: kPortfolioTextSecondary),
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
