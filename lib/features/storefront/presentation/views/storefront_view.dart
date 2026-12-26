import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/storefront/data/models/digital_product_model.dart';

/// Creator Digital Product Storefront (inspired by Gumroad).
class StorefrontView extends StatefulWidget {
  final UserModel user;
  final bool isCurrentUser;

  const StorefrontView({
    super.key,
    required this.user,
    required this.isCurrentUser,
  });

  @override
  State<StorefrontView> createState() => _StorefrontViewState();
}

class _StorefrontViewState extends State<StorefrontView> {
  CollectionReference<Map<String, dynamic>> get _col => FirebaseFirestore.instance
      .collection('users')
      .doc(widget.user.uid)
      .collection('digital_products');

  Future<void> _showAddProductModal() async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '19');
    final urlCtrl = TextEditingController();
    String category = 'UI Kit';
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
              Text('Add Digital Product', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['UI Kit', 'Boilerplate', 'E-Book', 'Template']
                    .map((c) => ChoiceChip(
                          label: Text(c),
                          selected: c == category,
                          onSelected: (_) => setModalState(() => category = c),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 10),
              TextField(controller: titleCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Product Title')),
              const SizedBox(height: 8),
              TextField(controller: descCtrl, maxLines: 2, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Short description')),
              const SizedBox(height: 8),
              TextField(controller: priceCtrl, keyboardType: TextInputType.number, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Price USD (0 = Free)')),
              const SizedBox(height: 8),
              TextField(controller: urlCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Checkout or Download URL')),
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
                          if (titleCtrl.text.trim().isEmpty || urlCtrl.text.trim().isEmpty) return;
                          setModalState(() => saving = true);
                          final prod = DigitalProductModel(
                            id: '',
                            title: titleCtrl.text,
                            description: descCtrl.text,
                            category: category,
                            priceUsd: double.tryParse(priceCtrl.text.trim()) ?? 0,
                            checkoutUrl: urlCtrl.text,
                          );
                          await _col.add(prod.toMap());
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(saving ? 'Publishing...' : 'Publish Product', style: const TextStyle(fontWeight: FontWeight.w700)),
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
        title: const Text('Digital Storefront', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: widget.isCurrentUser
          ? FloatingActionButton.extended(
              backgroundColor: kPortfolioAccent,
              foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
              onPressed: _showAddProductModal,
              icon: const Icon(Icons.shopping_bag_outlined, size: 18),
              label: const Text('Add Product', style: TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      body: StreamBuilder<QuerySnapshot>(
        stream: _col.snapshots(),
        builder: (context, snapshot) {
          final docs = snapshot.data?.docs ?? const [];
          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  'No digital products listed yet.\nSell or share Flutter UI kits, FastAPI boilerplates, e-books, or interview templates.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                ),
              ),
            );
          }

          final items = docs.map(DigitalProductModel.fromDoc).toList();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final p = items[index];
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
                          child: Text(p.title, style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 15.5)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: kPortfolioAccent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(p.formattedPrice, style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 12)),
                        ),
                      ],
                    ),
                    Text(p.category, style: TextStyle(color: kPortfolioTextMuted, fontSize: 11.5)),
                    if (p.description.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(p.description, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (widget.isCurrentUser)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 18),
                            onPressed: () => _col.doc(p.id).delete(),
                          ),
                        const Spacer(),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPortfolioAccent,
                            foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                          ),
                          onPressed: () => launchUrl(Uri.parse(p.checkoutUrl), mode: LaunchMode.externalApplication),
                          icon: const Icon(Icons.open_in_new_rounded, size: 15),
                          label: Text(p.priceUsd <= 0 ? 'Get Free' : 'Buy Now'),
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
