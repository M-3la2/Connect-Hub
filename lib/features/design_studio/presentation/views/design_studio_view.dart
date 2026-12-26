import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/adapters/provider_adapters.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/design_studio/data/models/design_studio_models.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Module 3: Design & Creative Portfolio Studio.
/// Covers Multi-Page Reorderable Builder, Custom Domain CNAME/SSL Setup,
/// Spatial Design Critique Pins, Moodboards, and Portfolio A/B Testing.
class DesignStudioView extends StatefulWidget {
  final UserModel user;

  const DesignStudioView({super.key, required this.user});

  @override
  State<DesignStudioView> createState() => _DesignStudioViewState();
}

class _DesignStudioViewState extends State<DesignStudioView> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);
  final List<String> _pages = ['Home Hero', 'Case Studies & Prototypes', 'About & Bio', 'Contact & Hire Me'];
  final _domainCtrl = TextEditingController();
  String? _domainStatus;
  final List<CritiquePinModel> _pins = [
    const CritiquePinModel(
      id: 'p1',
      pinNumber: 1,
      x: 0.28,
      y: 0.35,
      authorName: 'Design Reviewer',
      comment: 'Increase CTA contrast ratio for WCAG AA compliance.',
    ),
  ];

  @override
  void dispose() {
    _tabs.dispose();
    _domainCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePageOrder() async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.user.uid)
        .collection('portfolio_builder')
        .doc('layout')
        .set({'pages': _pages, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Multi-page portfolio order saved!')),
      );
    }
  }

  Future<void> _saveCustomDomain() async {
    final domain = _domainCtrl.text.trim().toLowerCase();
    if (!CustomDomainConfig.isValidDomainSyntax(domain)) {
      setState(() => _domainStatus = 'Invalid domain format (example: portfolio.yourdomain.com)');
      return;
    }
    final cfg = CustomDomainConfig(domain: domain, verificationStatus: 'pending_dns', sslStatus: 'pending');
    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.user.uid)
        .collection('portfolio_builder')
        .doc('custom_domain')
        .set(cfg.toMap(), SetOptions(merge: true));
    setState(() {
      _domainStatus =
          'Saved as Pending DNS Verification. Add a CNAME record pointing "$domain" → "connecthub-hub-2026.web.app".';
    });
  }

  @override
  Widget build(BuildContext context) {
    final ab = const PortfolioAbTestModel(
      variantAHeadline: 'Full-Stack Flutter & AI Engineer',
      variantBHeadline: 'I Ship Production Mobile & AI Products',
      viewsA: 64,
      clicksA: 7,
      viewsB: 62,
      clicksB: 11,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Design Portfolio Studio', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Page Builder'),
            Tab(text: 'Custom Domain'),
            Tab(text: 'Critique Pins'),
            Tab(text: 'A/B & Moodboards'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // Tab 1: Reorderable Multi-Page Builder
          Column(
            children: [
              Expanded(
                child: ReorderableListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _pages.length,
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex--;
                      final item = _pages.removeAt(oldIndex);
                      _pages.insert(newIndex, item);
                    });
                  },
                  itemBuilder: (_, i) => Card(
                    key: ValueKey(_pages[i]),
                    color: AppColors.card,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: Icon(Icons.drag_handle_rounded, color: kPortfolioAccent),
                      title: Text(_pages[i], style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
                      subtitle: Text('Page ${i + 1} · Drag to reorder', style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPortfolioAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _savePageOrder,
                    child: const Text('Publish Page Order', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
              ),
            ],
          ),
          // Tab 2: Custom Domain CNAME & SSL
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Provider: ${ProviderAdapterRegistry.customDomains.name} (${ProviderAdapterRegistry.customDomains.badgeLabel})',
                style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _domainCtrl,
                decoration: const InputDecoration(
                  labelText: 'Custom Domain (e.g. portfolio.yourname.com)',
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: _saveCustomDomain,
                child: const Text('Save & Show DNS Instructions', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              if (_domainStatus != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
                  ),
                  child: Text(_domainStatus!, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13)),
                ),
              ],
            ],
          ),
          // Tab 3: Spatial Design Critique Pins
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Tap the mockup canvas below to drop a numbered critique pin:',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, box) {
                  return GestureDetector(
                    onTapDown: (details) {
                      final x = (details.localPosition.dx / box.maxWidth).clamp(0.05, 0.95);
                      final y = (details.localPosition.dy / 180.0).clamp(0.05, 0.95);
                      setState(() {
                        _pins.add(CritiquePinModel(
                          id: 'p${_pins.length + 1}',
                          pinNumber: _pins.length + 1,
                          x: x,
                          y: y,
                          authorName: widget.user.name,
                          comment: 'New spatial critique note at (${(x * 100).round()}%, ${(y * 100).round()}%)',
                        ));
                      });
                    },
                    child: Container(
                      height: 180,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.glassBorder),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Text('Interactive UI Mockup Canvas',
                                style: TextStyle(color: kPortfolioTextSecondary)),
                          ),
                          ..._pins.map((pin) => Positioned(
                                left: pin.x * box.maxWidth - 12,
                                top: pin.y * 180 - 12,
                                child: CircleAvatar(
                                  radius: 12,
                                  backgroundColor: pin.resolved ? const Color(0xFF10B981) : kPortfolioAccent,
                                  child: Text('${pin.pinNumber}',
                                      style: const TextStyle(
                                          color: Colors.black, fontSize: 11, fontWeight: FontWeight.w900)),
                                ),
                              )),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              ..._pins.asMap().entries.map((e) => ListTile(
                    tileColor: AppColors.card,
                    title: Text('Pin #${e.value.pinNumber} · ${e.value.authorName}',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 13.5)),
                    subtitle: Text(e.value.comment, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                    trailing: TextButton(
                      onPressed: () {
                        setState(() {
                          final p = _pins[e.key];
                          _pins[e.key] = CritiquePinModel(
                            id: p.id,
                            pinNumber: p.pinNumber,
                            x: p.x,
                            y: p.y,
                            authorName: p.authorName,
                            comment: p.comment,
                            resolved: !p.resolved,
                          );
                        });
                      },
                      child: Text(e.value.resolved ? 'Resolved' : 'Resolve'),
                    ),
                  )),
            ],
          ),
          // Tab 4: Portfolio A/B Testing & Moodboards
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Privacy-Safe Headline A/B Test',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('A: "${ab.variantAHeadline}" → ${ab.ctrA.toStringAsFixed(1)}% Hire Me CTR (${ab.viewsA} views)',
                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
                    const SizedBox(height: 4),
                    Text('B: "${ab.variantBHeadline}" → ${ab.ctrB.toStringAsFixed(1)}% Hire Me CTR (${ab.viewsB} views)',
                        style: TextStyle(color: const Color(0xFF10B981), fontSize: 12.5, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                      ab.hasMinimumSampleSize
                          ? 'Sample size threshold met (100+ views).'
                          : 'Collecting more views before declaring a winner.',
                      style: TextStyle(color: kPortfolioAccent, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
