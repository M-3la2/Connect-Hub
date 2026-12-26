import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/services/portfolio_sync_service.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Configures Live Timezone-Aware Availability Status + Sponsor / Tip Jar URL.
Future<void> showAvailabilityAndSponsorSheet({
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
    builder: (_) => _AvailabilityAndSponsorBody(user: user, onShowSnack: onShowSnack),
  );
}

class _AvailabilityAndSponsorBody extends StatefulWidget {
  final UserModel user;
  final Function(String, {required bool isError}) onShowSnack;

  const _AvailabilityAndSponsorBody({required this.user, required this.onShowSnack});

  @override
  State<_AvailabilityAndSponsorBody> createState() => _AvailabilityAndSponsorBodyState();
}

class _AvailabilityAndSponsorBodyState extends State<_AvailabilityAndSponsorBody> {
  static const _modes = [
    'Open to Full-Time',
    'Open to Freelance',
    'Available for Mentorship',
    'Heads-Down Building',
  ];

  late String _selectedMode;
  late final TextEditingController _tzCtrl;
  late final TextEditingController _sponsorCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedMode = _modes.contains(widget.user.availabilityStatus)
        ? widget.user.availabilityStatus!
        : _modes.first;
    _tzCtrl = TextEditingController(
      text: widget.user.timezoneLabel ?? 'UTC+2 (Cairo / Europe)',
    );
    _sponsorCtrl = TextEditingController(text: widget.user.sponsorUrl ?? '');
  }

  @override
  void dispose() {
    _tzCtrl.dispose();
    _sponsorCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(widget.user.uid).set({
        'availabilityStatus': _selectedMode,
        'timezoneLabel': _tzCtrl.text.trim(),
        'sponsorUrl': _sponsorCtrl.text.trim(),
      }, SetOptions(merge: true));
      if (widget.user.websiteGenerated) {
        await PortfolioSyncService().syncUserPortfolio(widget.user.uid);
      }
      if (mounted) {
        Navigator.pop(context);
        widget.onShowSnack('Availability & Sponsor link saved!', isError: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        widget.onShowSnack('Failed to save: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
            Text('Availability & Sponsor / Tip Jar', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _modes
                  .map((m) => ChoiceChip(
                        label: Text(m),
                        selected: m == _selectedMode,
                        onSelected: (_) => setState(() => _selectedMode = m),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tzCtrl,
              style: TextStyle(color: kPortfolioTextPrimary),
              decoration: InputDecoration(
                labelText: 'Timezone Label',
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _sponsorCtrl,
              style: TextStyle(color: kPortfolioTextPrimary),
              decoration: InputDecoration(
                labelText: 'GitHub Sponsors / BuyMeACoffee URL (optional)',
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving...' : 'Save Availability & Sponsor', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
