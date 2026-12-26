import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/data/models/service_package_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Opens the 1:1 Mentorship & Service Packages manager/booking sheet.
Future<void> showServicePackagesSheet({
  required BuildContext context,
  required UserModel user,
  required bool isCurrentUser,
  required Function(String, {required bool isError}) onShowSnack,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.80,
      child: _ServicePackagesBody(
        user: user,
        isCurrentUser: isCurrentUser,
        onShowSnack: onShowSnack,
      ),
    ),
  );
}

class _ServicePackagesBody extends StatefulWidget {
  final UserModel user;
  final bool isCurrentUser;
  final Function(String, {required bool isError}) onShowSnack;

  const _ServicePackagesBody({
    required this.user,
    required this.isCurrentUser,
    required this.onShowSnack,
  });

  @override
  State<_ServicePackagesBody> createState() => _ServicePackagesBodyState();
}

class _ServicePackagesBodyState extends State<_ServicePackagesBody> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController(text: '0');
  final _bookingCtrl = TextEditingController();
  String _category = 'Mentorship';
  int _duration = 30;
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _bookingCtrl.dispose();
    super.dispose();
  }

  Future<void> _addService() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final price = double.tryParse(_priceCtrl.text.trim()) ?? 0;
      final pkg = ServicePackageModel(
        id: '',
        title: _titleCtrl.text,
        description: _descCtrl.text,
        category: _category,
        durationMinutes: _duration,
        priceUsd: price < 0 ? 0 : price,
        bookingUrl: _bookingCtrl.text,
      );
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.uid)
          .collection('services')
          .add(pkg.toMap());
      _titleCtrl.clear();
      _descCtrl.clear();
      _bookingCtrl.clear();
      if (mounted) {
        setState(() => _saving = false);
        widget.onShowSnack('Service package published!', isError: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        widget.onShowSnack('Failed to add service: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final col = FirebaseFirestore.instance
        .collection('users')
        .doc(widget.user.uid)
        .collection('services');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.glassBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              '1:1 Mentorship & Service Packages',
              style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Offer career mentorship calls, code reviews, or fixed-scope freelance sprints.',
              style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView(
                children: [
                  if (widget.isCurrentUser) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            children: ['Mentorship', 'Code Review', 'Freelance', 'Consulting']
                                .map((c) => ChoiceChip(
                                      label: Text(c),
                                      selected: c == _category,
                                      onSelected: (_) => setState(() => _category = c),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _titleCtrl,
                            style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                            decoration: _dec('Title (e.g. 30-min Flutter Architecture Review)'),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _descCtrl,
                            maxLines: 2,
                            style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                            decoration: _dec('What is included in this session or package?'),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _priceCtrl,
                                  keyboardType: TextInputType.number,
                                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                                  decoration: _dec('Price USD (0 = Free)'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              DropdownButton<int>(
                                value: _duration,
                                dropdownColor: AppColors.surface,
                                items: const [15, 30, 45, 60]
                                    .map((m) => DropdownMenuItem(value: m, child: Text('$m min')))
                                    .toList(),
                                onChanged: (v) => setState(() => _duration = v ?? 30),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _bookingCtrl,
                            style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                            decoration: _dec('Booking URL (Cal.com / Calendly, optional)'),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kPortfolioAccent,
                                foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: _saving ? null : _addService,
                              child: Text(_saving ? 'Adding...' : 'Add Offering', style: const TextStyle(fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  StreamBuilder<QuerySnapshot>(
                    stream: col.snapshots(),
                    builder: (context, snapshot) {
                      final docs = snapshot.data?.docs ?? const [];
                      if (docs.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(
                            'No mentorship or service offerings listed yet.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: kPortfolioTextMuted),
                          ),
                        );
                      }
                      final items = docs.map(ServicePackageModel.fromDoc).toList();
                      return Column(
                        children: items.map((pkg) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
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
                                      child: Text(
                                        pkg.title,
                                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 14.5),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: kPortfolioAccent.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(100),
                                      ),
                                      child: Text(
                                        '${pkg.formattedPrice} • ${pkg.durationMinutes}m',
                                        style: TextStyle(color: kPortfolioAccent, fontSize: 11.5, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ],
                                ),
                                if (pkg.description.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(pkg.description, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                                ],
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Text(pkg.category, style: TextStyle(color: kPortfolioTextMuted, fontSize: 11.5)),
                                    const Spacer(),
                                    if (widget.isCurrentUser)
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 18),
                                        onPressed: () => col.doc(pkg.id).delete(),
                                      )
                                    else if (pkg.bookingUrl != null && pkg.bookingUrl!.isNotEmpty)
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent),
                                        onPressed: () => launchUrl(
                                          Uri.parse(pkg.bookingUrl!),
                                          mode: LaunchMode.externalApplication,
                                        ),
                                        child: const Text('Book Slot'),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: kPortfolioTextMuted, fontSize: 12.5),
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );
}
