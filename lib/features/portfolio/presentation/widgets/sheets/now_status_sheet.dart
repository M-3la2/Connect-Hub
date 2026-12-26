import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Live "/now" Status editor (inspired by NowNowNow.com).
Future<void> showNowStatusSheet({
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
    builder: (_) => _NowStatusBody(user: user, onShowSnack: onShowSnack),
  );
}

class _NowStatusBody extends StatefulWidget {
  final UserModel user;
  final Function(String, {required bool isError}) onShowSnack;

  const _NowStatusBody({required this.user, required this.onShowSnack});

  @override
  State<_NowStatusBody> createState() => _NowStatusBodyState();
}

class _NowStatusBodyState extends State<_NowStatusBody> {
  final _buildingCtrl = TextEditingController();
  final _learningCtrl = TextEditingController();
  final _openToCtrl = TextEditingController(text: 'Full-time roles & AI consulting');
  bool _saving = false;

  @override
  void dispose() {
    _buildingCtrl.dispose();
    _learningCtrl.dispose();
    _openToCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(widget.user.uid).set({
        'nowStatus': {
          'building': _buildingCtrl.text.trim(),
          'learning': _learningCtrl.text.trim(),
          'openTo': _openToCtrl.text.trim(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true));
      if (mounted) {
        Navigator.pop(context);
        widget.onShowSnack('Live /now status updated!', isError: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        widget.onShowSnack('Failed to save /now status: $e', isError: true);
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
            Text('Live /now Status Card', style: TextStyle(color: kPortfolioTextPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Tell visitors what you are focused on right now.', style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
            const SizedBox(height: 12),
            TextField(controller: _buildingCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Currently Building')),
            const SizedBox(height: 8),
            TextField(controller: _learningCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Currently Learning / Reading')),
            const SizedBox(height: 8),
            TextField(controller: _openToCtrl, style: TextStyle(color: kPortfolioTextPrimary), decoration: _dec('Open To This Month')),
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
                child: Text(_saving ? 'Saving...' : 'Update /now Card', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dec(String label) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      );
}
