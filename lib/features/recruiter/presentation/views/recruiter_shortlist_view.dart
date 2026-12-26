import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/recruiter/data/models/shortlist_candidate_model.dart';

/// Recruiter Talent Shortlist & Side-by-Side Candidate Comparison Matrix.
class RecruiterShortlistView extends StatefulWidget {
  final UserModel currentUser;

  const RecruiterShortlistView({super.key, required this.currentUser});

  @override
  State<RecruiterShortlistView> createState() => _RecruiterShortlistViewState();
}

class _RecruiterShortlistViewState extends State<RecruiterShortlistView> {
  final Set<String> _compareIds = <String>{};

  CollectionReference<Map<String, dynamic>> get _shortlistCol => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.currentUser.uid)
      .collection('recruiter_shortlist');

  Future<void> _importPublicPortfoliosToShortlist() async {
    final snap = await FirebaseFirestore.instance
        .collection('public_portfolios')
        .limit(10)
        .get();
    for (final doc in snap.docs) {
      final data = doc.data();
      final uid = (data['uid'] as String?) ?? doc.id;
      final candidate = ShortlistCandidateModel(
        id: uid,
        candidateUid: uid,
        name: (data['displayName'] as String?) ?? (data['name'] as String?) ?? 'Builder',
        headline: (data['headline'] as String?) ?? '',
        skills: (data['skills'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        projectsCount: (data['projects'] as List<dynamic>? ?? []).length,
        experienceCount: (data['experience'] as List<dynamic>? ?? []).length,
        portfolioUrl: data['publicPortfolioUrl'] as String?,
      );
      await _shortlistCol.doc(uid).set(candidate.toMap(), SetOptions(merge: true));
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Loaded ${snap.docs.length} public portfolio(s) into shortlist.')),
      );
    }
  }

  void _showComparisonDialog(List<ShortlistCandidateModel> selected) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: [
                const DataColumn(label: Text('Metric')),
                ...selected.map((c) => DataColumn(
                      label: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    )),
              ],
              rows: [
                DataRow(cells: [
                  const DataCell(Text('Headline')),
                  ...selected.map((c) => DataCell(Text(c.headline.isEmpty ? '-' : c.headline))),
                ]),
                DataRow(cells: [
                  const DataCell(Text('Projects')),
                  ...selected.map((c) => DataCell(Text('${c.projectsCount}'))),
                ]),
                DataRow(cells: [
                  const DataCell(Text('Roles')),
                  ...selected.map((c) => DataCell(Text('${c.experienceCount}'))),
                ]),
                DataRow(cells: [
                  const DataCell(Text('Top Skills')),
                  ...selected.map((c) => DataCell(Text(c.skills.take(4).join(', ')))),
                ]),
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
        title: const Text('Recruiter Shortlists', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        actions: [
          TextButton.icon(
            onPressed: _importPublicPortfoliosToShortlist,
            icon: Icon(Icons.person_search_rounded, size: 18, color: kPortfolioAccent),
            label: Text('Discover', style: TextStyle(color: kPortfolioAccent)),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _shortlistCol.snapshots(),
        builder: (context, snapshot) {
          final candidates = (snapshot.data?.docs ?? const [])
              .map(ShortlistCandidateModel.fromDoc)
              .toList();

          if (candidates.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'No shortlisted candidates yet.\nTap Discover to pull verified public portfolios and compare them side-by-side.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent),
                      onPressed: _importPublicPortfoliosToShortlist,
                      icon: const Icon(Icons.person_search_rounded),
                      label: const Text('Discover Verified Portfolios'),
                    ),
                  ],
                ),
              ),
            );
          }

          final selected = candidates.where((c) => _compareIds.contains(c.id)).toList();

          return Column(
            children: [
              if (selected.length >= 2)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPortfolioAccent,
                        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                      ),
                      onPressed: () => _showComparisonDialog(selected),
                      icon: const Icon(Icons.compare_arrows_rounded),
                      label: Text('Compare ${selected.length} Candidates Side-by-Side'),
                    ),
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: candidates.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final c = candidates[index];
                    final checked = _compareIds.contains(c.id);
                    return CheckboxListTile(
                      value: checked,
                      activeColor: kPortfolioAccent,
                      tileColor: AppColors.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: checked ? kPortfolioAccent : AppColors.glassBorder),
                      ),
                      title: Text(c.name, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                      subtitle: Text(
                        '${c.headline.isNotEmpty ? '${c.headline}\n' : ''}${c.projectsCount} projects • ${c.skills.take(4).join(', ')}',
                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                      ),
                      onChanged: (v) {
                        setState(() {
                          if (v == true && _compareIds.length < 3) {
                            _compareIds.add(c.id);
                          } else {
                            _compareIds.remove(c.id);
                          }
                        });
                      },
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
