import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/uses_stack/data/models/uses_item_model.dart';

/// Uses.tech-style `/uses` Gear, IDE & AI Stack Showcase.
class UsesStackView extends StatefulWidget {
  final UserModel user;
  final bool isCurrentUser;

  const UsesStackView({
    super.key,
    required this.user,
    required this.isCurrentUser,
  });

  @override
  State<UsesStackView> createState() => _UsesStackViewState();
}

class _UsesStackViewState extends State<UsesStackView> {
  static const List<String> _categories = [
    'Hardware',
    'Editor & Terminal',
    'AI & Agentic Stack',
    'Design & Productivity',
  ];

  CollectionReference<Map<String, dynamic>> get _ref => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('uses_stack');

  Future<void> _addItemSheet() async {
    String category = 'AI & Agentic Stack';
    final nameCtrl = TextEditingController();
    final whyCtrl = TextEditingController();
    final urlCtrl = TextEditingController();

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
                Text('Add Tool to /uses',
                    style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setSheetState(() => category = v ?? category),
                ),
                const SizedBox(height: 8),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Tool / Hardware Name')),
                const SizedBox(height: 8),
                TextField(
                  controller: whyCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Why I use it'),
                ),
                const SizedBox(height: 8),
                TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'URL / Dotfiles (optional)')),
                const SizedBox(height: 14),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty) return;
                    final item = UsesItemModel(
                      id: '',
                      category: category,
                      name: nameCtrl.text.trim(),
                      why: whyCtrl.text.trim(),
                      url: urlCtrl.text.trim(),
                    );
                    await _ref.add(item.toMap());
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Add to /uses', style: TextStyle(fontWeight: FontWeight.w800)),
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
        title: const Text('My /uses & AI Stack', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (widget.isCurrentUser)
            IconButton(
              tooltip: 'Add Tool',
              onPressed: _addItemSheet,
              icon: Icon(Icons.add_circle_outline_rounded, color: kPortfolioAccent),
            ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _ref.snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = (snap.data?.docs ?? [])
              .map((d) => UsesItemModel.fromMap(d.data(), d.id))
              .toList();

          if (items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.devices_other_rounded, size: 46, color: kPortfolioTextSecondary),
                    const SizedBox(height: 12),
                    Text('Your /uses stack is empty.',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                    if (widget.isCurrentUser) ...[
                      const SizedBox(height: 8),
                      ElevatedButton(onPressed: _addItemSheet, child: const Text('Add Your First Tool')),
                    ],
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: _categories.map((cat) {
              final catItems = items.where((it) => it.category == cat).toList();
              if (catItems.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, top: 6),
                    child: Text(cat,
                        style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
                  ...catItems.map((it) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(it.name,
                                      style: TextStyle(
                                          color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 14.5)),
                                  if (it.why.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(it.why, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                                  ],
                                ],
                              ),
                            ),
                            if (widget.isCurrentUser)
                              IconButton(
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                onPressed: () => _ref.doc(it.id).delete(),
                                icon: Icon(Icons.delete_outline_rounded, size: 18, color: kPortfolioTextSecondary),
                              ),
                          ],
                        ),
                      )),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
