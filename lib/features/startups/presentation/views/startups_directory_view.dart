import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/startups/data/models/startup_model.dart';

/// Filterable Startup Showcase Directory (inspired by YC Startup Directory).
class StartupsDirectoryView extends StatefulWidget {
  final UserModel currentUser;

  const StartupsDirectoryView({super.key, required this.currentUser});

  @override
  State<StartupsDirectoryView> createState() => _StartupsDirectoryViewState();
}

class _StartupsDirectoryViewState extends State<StartupsDirectoryView> {
  String _selectedIndustry = 'All';
  bool _hiringOnly = false;

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('startups');

  Future<void> _showAddStartupModal() async {
    final nameCtrl = TextEditingController();
    final pitchCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    String industry = 'AI';
    String stage = 'Pre-Seed';
    bool isHiring = true;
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
              Text('List Your Startup', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              TextField(controller: nameCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Startup Name')),
              const SizedBox(height: 8),
              TextField(controller: pitchCtrl, maxLines: 2, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('One-liner pitch')),
              const SizedBox(height: 8),
              TextField(controller: urlCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Website URL (optional)')),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['AI', 'Fintech', 'DevTools', 'SaaS', 'Consumer']
                    .map((ind) => ChoiceChip(
                          label: Text(ind),
                          selected: ind == industry,
                          onSelected: (_) => setModalState(() => industry = ind),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['Bootstrapped', 'Pre-Seed', 'Seed', 'Series A+']
                    .map((st) => ChoiceChip(
                          label: Text(st),
                          selected: st == stage,
                          onSelected: (_) => setModalState(() => stage = st),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Currently Hiring', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 14)),
                value: isHiring,
                onChanged: (v) => setModalState(() => isHiring = v),
              ),
              const SizedBox(height: 10),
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
                          if (nameCtrl.text.trim().isEmpty) return;
                          setModalState(() => saving = true);
                          final startup = StartupModel(
                            id: '',
                            founderUid: widget.currentUser.uid,
                            founderName: widget.currentUser.name,
                            name: nameCtrl.text,
                            oneLiner: pitchCtrl.text,
                            industry: industry,
                            stage: stage,
                            websiteUrl: urlCtrl.text,
                            isHiring: isHiring,
                          );
                          await _col.add(startup.toMap());
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(saving ? 'Publishing...' : 'Publish Startup', style: const TextStyle(fontWeight: FontWeight.w700)),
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
        title: const Text('Startup Directory', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showAddStartupModal,
        icon: const Icon(Icons.storefront_rounded, size: 18),
        label: const Text('List Startup', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Hiring Now'),
                  selected: _hiringOnly,
                  onSelected: (v) => setState(() => _hiringOnly = v),
                ),
                const SizedBox(width: 8),
                for (final ind in ['All', 'AI', 'Fintech', 'DevTools', 'SaaS', 'Consumer'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(ind),
                      selected: _selectedIndustry == ind,
                      onSelected: (_) => setState(() => _selectedIndustry = ind),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _col.orderBy('createdAt', descending: true).limit(50).snapshots(),
              builder: (context, snapshot) {
                final all = (snapshot.data?.docs ?? const []).map(StartupModel.fromDoc).toList();
                final filtered = all.where((s) {
                  if (_hiringOnly && !s.isHiring) return false;
                  if (_selectedIndustry != 'All' && s.industry != _selectedIndustry) return false;
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      'No startups listed matching this filter yet.',
                      style: TextStyle(color: kPortfolioTextMuted),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final s = filtered[index];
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
                                child: Text(s.name, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 16)),
                              ),
                              if (s.isHiring)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981).withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(100),
                                  ),
                                  child: const Text('Hiring', style: TextStyle(color: Color(0xFF10B981), fontSize: 11, fontWeight: FontWeight.w700)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('${s.industry} • ${s.stage} • Founded by ${s.founderName}', style: TextStyle(color: kPortfolioAccent, fontSize: 12, fontWeight: FontWeight.w600)),
                          if (s.oneLiner.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(s.oneLiner, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                          ],
                          if (s.websiteUrl != null && s.websiteUrl!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            TextButton.icon(
                              onPressed: () => launchUrl(Uri.parse(s.websiteUrl!), mode: LaunchMode.externalApplication),
                              icon: const Icon(Icons.open_in_new_rounded, size: 15),
                              label: const Text('Visit Startup'),
                            ),
                          ],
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
