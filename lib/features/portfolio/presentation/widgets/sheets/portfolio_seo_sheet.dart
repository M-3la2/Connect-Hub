import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/config/portfolio_config.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Portfolio SEO & OpenGraph Social Card Preview Studio (inspired by Framer).
Future<void> showPortfolioSeoSheet({
  required BuildContext context,
  required UserModel user,
  required Function(String, {required bool isError}) onShowSnack,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _PortfolioSeoBody(user: user, onShowSnack: onShowSnack),
  );
}

class _PortfolioSeoBody extends StatefulWidget {
  final UserModel user;
  final Function(String, {required bool isError}) onShowSnack;

  const _PortfolioSeoBody({required this.user, required this.onShowSnack});

  @override
  State<_PortfolioSeoBody> createState() => _PortfolioSeoBodyState();
}

class _PortfolioSeoBodyState extends State<_PortfolioSeoBody> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(
      text: '${widget.user.name} — ${widget.user.headline ?? 'Portfolio'}',
    );
    _descCtrl = TextEditingController(
      text: widget.user.about ?? widget.user.bio ?? 'Verified ConnectHub portfolio showcasing projects and experience.',
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSeo() async {
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(widget.user.uid).set({
        'seoTitle': _titleCtrl.text.trim(),
        'seoDescription': _descCtrl.text.trim(),
      }, SetOptions(merge: true));
      if (mounted) {
        Navigator.pop(context);
        widget.onShowSnack('Portfolio SEO & OpenGraph metadata saved!', isError: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        widget.onShowSnack('Failed to save SEO: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final slug = widget.user.profileSlug ?? widget.user.username ?? widget.user.uid;
    final url = widget.user.websiteUrl ?? PortfolioConfig.buildUrl(slug);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(color: AppColors.glassBorder, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Portfolio SEO & Social Preview', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Preview how your link card renders on LinkedIn, X, and WhatsApp.', style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
            const SizedBox(height: 14),

            // Live OpenGraph Social Card Preview
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    url.replaceFirst(RegExp(r'^https?://'), ''),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: kPortfolioTextMuted, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _titleCtrl.text.isEmpty ? widget.user.name : _titleCtrl.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 14.5),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _descCtrl.text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleCtrl,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
              decoration: InputDecoration(
                labelText: 'SEO / OG Title',
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _descCtrl,
              maxLines: 3,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
              decoration: InputDecoration(
                labelText: 'SEO / OG Description',
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPortfolioAccent,
                  foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _saving ? null : _saveSeo,
                child: Text(_saving ? 'Saving...' : 'Save SEO Metadata', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
