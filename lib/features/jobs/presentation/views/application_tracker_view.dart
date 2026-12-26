import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/jobs/data/models/job_application_tracker_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Kanban Job Application Pipeline Tracker (Saved -> Applied -> Interview -> Offer).
class ApplicationTrackerView extends StatefulWidget {
  final UserModel currentUser;

  const ApplicationTrackerView({super.key, required this.currentUser});

  @override
  State<ApplicationTrackerView> createState() => _ApplicationTrackerViewState();
}

class _ApplicationTrackerViewState extends State<ApplicationTrackerView> {
  ApplicationStage _filterStage = ApplicationStage.saved;

  CollectionReference<Map<String, dynamic>> get _col => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.currentUser.uid)
      .collection('tracked_applications');

  Future<void> _showAddModal() async {
    final companyCtrl = TextEditingController();
    final roleCtrl = TextEditingController();
    final salaryCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    ApplicationStage stage = _filterStage;
    bool saving = false;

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
              Text('Track Job Application', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ApplicationStage.values
                    .map((s) => ChoiceChip(
                          label: Text(s.label),
                          selected: s == stage,
                          onSelected: (_) => setModalState(() => stage = s),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 10),
              TextField(controller: companyCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Company')),
              const SizedBox(height: 8),
              TextField(controller: roleCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Role Title')),
              const SizedBox(height: 8),
              TextField(controller: salaryCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Salary Target (optional)')),
              const SizedBox(height: 8),
              TextField(controller: notesCtrl, maxLines: 2, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Interview notes / follow-up reminder')),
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
                  onPressed: saving
                      ? null
                      : () async {
                          if (companyCtrl.text.trim().isEmpty || roleCtrl.text.trim().isEmpty) return;
                          setModalState(() => saving = true);
                          final item = TrackedApplicationModel(
                            id: '',
                            company: companyCtrl.text,
                            role: roleCtrl.text,
                            salaryTarget: salaryCtrl.text,
                            stage: stage,
                            notes: notesCtrl.text,
                          );
                          await _col.add(item.toMap());
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(saving ? 'Saving...' : 'Add to Pipeline', style: const TextStyle(fontWeight: FontWeight.w700)),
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
        title: const Text('Application Pipeline', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showAddModal,
        icon: const Icon(Icons.add_rounded, size: 18),
        label: const Text('Add Job', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _col.orderBy('updatedAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          final all = (snapshot.data?.docs ?? const []).map(TrackedApplicationModel.fromDoc).toList();
          final filtered = all.where((a) => a.stage == _filterStage).toList();

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: ApplicationStage.values.map((s) {
                    final count = all.where((a) => a.stage == s).length;
                    final selected = s == _filterStage;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('${s.label} ($count)'),
                        selected: selected,
                        onSelected: (_) => setState(() => _filterStage = s),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'No applications in "${_filterStage.label}" yet.',
                          style: TextStyle(color: kPortfolioTextMuted),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final app = filtered[index];
                          final next = app.stage.nextStage;
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.glassBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text('${app.role} @ ${app.company}', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15)),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFEF4444)),
                                      onPressed: () => _col.doc(app.id).delete(),
                                    ),
                                  ],
                                ),
                                if (app.salaryTarget != null)
                                  Text('Target: ${app.salaryTarget}', style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.w700)),
                                if (app.notes != null) ...[
                                  const SizedBox(height: 4),
                                  Text(app.notes!, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
                                ],
                                if (next != null) ...[
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: () => _col.doc(app.id).update({
                                        'stage': next.id,
                                        'updatedAt': FieldValue.serverTimestamp(),
                                      }),
                                      icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                                      label: Text('Move to ${next.label}'),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
