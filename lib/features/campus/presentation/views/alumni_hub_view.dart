import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// University & Campus Alumni Hub (inspired by Handshake).
class AlumniHubView extends StatefulWidget {
  final UserModel currentUser;

  const AlumniHubView({super.key, required this.currentUser});

  @override
  State<AlumniHubView> createState() => _AlumniHubViewState();
}

class _AlumniHubViewState extends State<AlumniHubView> {
  final _searchCtrl = TextEditingController();

  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('campus_profiles');

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showJoinCampusModal() async {
    final uniCtrl = TextEditingController();
    final majorCtrl = TextEditingController(text: 'Computer Science');
    final gradCtrl = TextEditingController(text: '2026');
    String roleType = 'Student';
    bool saving = false;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
              Text('Join Your University Network', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['Student', 'Alumni', 'Mentor']
                    .map((r) => ChoiceChip(
                          label: Text(r),
                          selected: r == roleType,
                          onSelected: (_) => setModalState(() => roleType = r),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 10),
              TextField(controller: uniCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('University Name (e.g. Cairo University)')),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: TextField(controller: majorCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Major'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: gradCtrl, keyboardType: TextInputType.number, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Grad Year'))),
                ],
              ),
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
                          if (uniCtrl.text.trim().isEmpty) return;
                          setModalState(() => saving = true);
                          await _col.doc(widget.currentUser.uid).set({
                            'uid': widget.currentUser.uid,
                            'name': widget.currentUser.name,
                            'headline': widget.currentUser.headline ?? '',
                            'university': uniCtrl.text.trim(),
                            'major': majorCtrl.text.trim(),
                            'gradYear': gradCtrl.text.trim(),
                            'roleType': roleType,
                            'updatedAt': FieldValue.serverTimestamp(),
                          }, SetOptions(merge: true));
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(saving ? 'Saving...' : 'Join Campus Directory', style: const TextStyle(fontWeight: FontWeight.w700)),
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
        title: const Text('University & Alumni Hub', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showJoinCampusModal,
        icon: const Icon(Icons.school_rounded, size: 18),
        label: const Text('Add Campus', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
              decoration: InputDecoration(
                hintText: 'Filter by university or major...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _col.limit(50).snapshots(),
              builder: (context, snapshot) {
                final q = _searchCtrl.text.trim().toLowerCase();
                final docs = (snapshot.data?.docs ?? const []).where((d) {
                  if (q.isEmpty) return true;
                  final data = d.data() as Map<String, dynamic>? ?? {};
                  return '${data['university']} ${data['major']} ${data['name']}'.toLowerCase().contains(q);
                }).toList();

                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Text(
                        'No campus members found yet.\nAdd your university to connect with students, alumni & mentors!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  itemCount: docs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final m = docs[index].data() as Map<String, dynamic>? ?? {};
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
                              Expanded(child: Text((m['name'] as String?) ?? 'Member', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15))),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: kPortfolioAccent.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(100)),
                                child: Text((m['roleType'] as String?) ?? 'Student', style: TextStyle(color: kPortfolioAccent, fontSize: 11, fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text('${m['university'] ?? ''} • ${m['major'] ?? ''} (${m['gradYear'] ?? ''})', style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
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
