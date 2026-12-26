import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/skill_trees/data/models/skill_tree_model.dart';

/// Interactive Visual Skill Trees screen (inspired by roadmap.sh).
class SkillTreesView extends StatefulWidget {
  final UserModel currentUser;

  const SkillTreesView({super.key, required this.currentUser});

  @override
  State<SkillTreesView> createState() => _SkillTreesViewState();
}

class _SkillTreesViewState extends State<SkillTreesView> {
  SkillTreeTemplate _selectedTree = SkillTreeTemplate.templates.first;

  DocumentReference<Map<String, dynamic>> _docRef(String treeId) => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.currentUser.uid)
      .collection('skill_tree_progress')
      .doc(treeId);

  Future<void> _toggleNode(String treeId, String nodeId, bool currentlyDone) async {
    await _docRef(treeId).set({
      'completedIds': currentlyDone
          ? FieldValue.arrayRemove([nodeId])
          : FieldValue.arrayUnion([nodeId]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Interactive Skill Trees', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: SkillTreeTemplate.templates.map((tree) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(tree.title),
                    selected: tree.id == _selectedTree.id,
                    onSelected: (_) => setState(() => _selectedTree = tree),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: _docRef(_selectedTree.id).snapshots(),
              builder: (context, snapshot) {
                final completed = ((snapshot.data?.data()?['completedIds'] as List<dynamic>?) ?? const [])
                    .map((e) => e.toString())
                    .toSet();
                final pct = _selectedTree.masteryPercent(completed);

                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.4)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(_selectedTree.title, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 16)),
                              ),
                              Text('${pct.round()}% Mastered', style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: pct / 100,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(8),
                            color: kPortfolioAccent,
                            backgroundColor: AppColors.surfaceVariant,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...List.generate(_selectedTree.nodes.length, (i) {
                      final node = _selectedTree.nodes[i];
                      final done = completed.contains(node.id);
                      return Column(
                        children: [
                          CheckboxListTile(
                            value: done,
                            activeColor: kPortfolioAccent,
                            tileColor: AppColors.card,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: done ? kPortfolioAccent : AppColors.glassBorder),
                            ),
                            title: Text(node.title, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 14)),
                            subtitle: Text('Stage ${i + 1} • ${node.phase}', style: TextStyle(color: kPortfolioTextMuted, fontSize: 12)),
                            onChanged: (_) => _toggleNode(_selectedTree.id, node.id, done),
                          ),
                          if (i + 1 < _selectedTree.nodes.length)
                            Container(width: 2, height: 14, color: done ? kPortfolioAccent : AppColors.glassBorder),
                        ],
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
