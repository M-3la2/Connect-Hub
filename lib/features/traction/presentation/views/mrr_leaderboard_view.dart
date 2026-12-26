import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/traction/data/models/mrr_project_model.dart';

/// TrustMRR / Indie Hackers-style Verified MRR & Traction Leaderboard.
class MrrLeaderboardView extends StatefulWidget {
  final UserModel currentUser;

  const MrrLeaderboardView({super.key, required this.currentUser});

  @override
  State<MrrLeaderboardView> createState() => _MrrLeaderboardViewState();
}

class _MrrLeaderboardViewState extends State<MrrLeaderboardView> {
  bool _acquisitionOnly = false;

  CollectionReference<Map<String, dynamic>> get _ref =>
      FirebaseFirestore.instance.collection('mrr_projects');

  Future<void> _submitProjectSheet() async {
    final nameCtrl = TextEditingController();
    final taglineCtrl = TextEditingController();
    final mrrCtrl = TextEditingController(text: '2400');
    final growthCtrl = TextEditingController(text: '18');
    final usersCtrl = TextEditingController(text: '350');
    final askingCtrl = TextEditingController();
    bool forSale = false;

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
                Text('List Product on MRR Leaderboard',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Product Name')),
                const SizedBox(height: 8),
                TextField(controller: taglineCtrl, decoration: const InputDecoration(labelText: 'One-Line Pitch')),
                const SizedBox(height: 8),
                TextField(
                  controller: mrrCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Monthly Recurring Revenue (USD)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: growthCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'MoM Growth (%)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: usersCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Active Users'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: forSale,
                  title: Text('Open to Acquisition', style: TextStyle(color: kPortfolioTextPrimary)),
                  onChanged: (v) => setSheetState(() => forSale = v),
                ),
                if (forSale)
                  TextField(
                    controller: askingCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Asking Price (USD)'),
                  ),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final model = MrrProjectModel(
                      id: '',
                      founderUid: widget.currentUser.uid,
                      founderName: widget.currentUser.name,
                      projectName: nameCtrl.text.trim(),
                      tagline: taglineCtrl.text.trim(),
                      mrrUsd: double.tryParse(mrrCtrl.text.trim()) ?? 0,
                      momGrowthPercent: double.tryParse(growthCtrl.text.trim()) ?? 0,
                      activeUsers: int.tryParse(usersCtrl.text.trim()) ?? 0,
                      openToAcquisition: forSale,
                      askingPriceUsd: forSale ? double.tryParse(askingCtrl.text.trim()) : null,
                    );
                    await _ref.add(model.toMap());
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Publish Traction', style: TextStyle(fontWeight: FontWeight.w800)),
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
        title: const Text('MRR & Traction', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'List Product',
            onPressed: _submitProjectSheet,
            icon: Icon(Icons.add_chart_rounded, color: kPortfolioAccent),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Open to Acquisition'),
                  selected: _acquisitionOnly,
                  onSelected: (v) => setState(() => _acquisitionOnly = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _ref.orderBy('mrrUsd', descending: true).limit(40).snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final all = (snap.data?.docs ?? [])
                    .map((d) => MrrProjectModel.fromMap(d.data(), d.id))
                    .toList();
                final list = _acquisitionOnly ? all.where((p) => p.openToAcquisition).toList() : all;

                if (list.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.leaderboard_outlined, size: 46, color: kPortfolioTextSecondary),
                          const SizedBox(height: 12),
                          Text('No products listed on the MRR leaderboard yet.',
                              style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: _submitProjectSheet,
                            child: const Text('Publish Your Product Traction'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final p = list[i];
                    final mult = p.revenueMultiple;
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
                              Text('#${i + 1}',
                                  style: TextStyle(
                                      color: kPortfolioAccent, fontWeight: FontWeight.w900, fontSize: 16)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(p.projectName,
                                    style: TextStyle(
                                        color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15.5)),
                              ),
                              Text('\$${p.mrrUsd.toStringAsFixed(0)}/mo',
                                  style: const TextStyle(
                                      color: Color(0xFF10B981), fontWeight: FontWeight.w900, fontSize: 15)),
                            ],
                          ),
                          if (p.tagline.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(p.tagline, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                          ],
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            children: [
                              Text('By ${p.founderName}',
                                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                              Text('MoM: +${p.momGrowthPercent.toStringAsFixed(0)}%',
                                  style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.w700)),
                              Text('${p.activeUsers} users',
                                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                              if (p.openToAcquisition)
                                Text(
                                  mult != null
                                      ? 'For Sale · ${mult}x ARR'
                                      : 'Open to Acquisition',
                                  style: const TextStyle(
                                      color: Colors.amber, fontSize: 12, fontWeight: FontWeight.w800),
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
