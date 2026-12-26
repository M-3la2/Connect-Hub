import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/referrals/data/models/referral_offer_model.dart';

/// Warm Employee Referral Marketplace (inspired by Refer.me).
class ReferralsView extends StatefulWidget {
  final UserModel currentUser;

  const ReferralsView({super.key, required this.currentUser});

  @override
  State<ReferralsView> createState() => _ReferralsViewState();
}

class _ReferralsViewState extends State<ReferralsView> {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('referral_offers');

  Future<void> _showOfferReferralModal() async {
    if (!widget.currentUser.isWorkVerified ||
        (widget.currentUser.verifiedWorkDomain?.isEmpty ?? true)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verify your corporate work email first to offer employee referrals!'),
        ),
      );
      return;
    }

    final rolesCtrl = TextEditingController(text: 'Flutter, Backend, AI Engineers');
    final notesCtrl = TextEditingController();
    bool posting = false;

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
              Text(
                'Offer Referrals @${widget.currentUser.verifiedWorkDomain}',
                style: TextStyle(color: kPortfolioTextPrimary, fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: rolesCtrl,
                style: TextStyle(color: kPortfolioTextPrimary),
                decoration: InputDecoration(
                  hintText: 'Roles you can refer for',
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: notesCtrl,
                maxLines: 3,
                style: TextStyle(color: kPortfolioTextPrimary),
                decoration: InputDecoration(
                  hintText: 'What makes a strong referral candidate?',
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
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
                  onPressed: posting
                      ? null
                      : () async {
                          setModalState(() => posting = true);
                          final offer = ReferralOfferModel(
                            id: '',
                            insiderUid: widget.currentUser.uid,
                            insiderName: widget.currentUser.name,
                            companyDomain: widget.currentUser.verifiedWorkDomain!,
                            rolesAccepting: rolesCtrl.text,
                            notes: notesCtrl.text,
                          );
                          await _col.add(offer.toMap());
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  child: Text(posting ? 'Publishing...' : 'Publish Referral Offer', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _requestReferral(ReferralOfferModel offer) async {
    await _col.doc(offer.id).collection('requests').doc(widget.currentUser.uid).set({
      'requesterUid': widget.currentUser.uid,
      'requesterName': widget.currentUser.name,
      'requesterEmail': widget.currentUser.email,
      if (widget.currentUser.websiteUrl != null) 'portfolioUrl': widget.currentUser.websiteUrl,
      'requestedAt': FieldValue.serverTimestamp(),
    });
    await _col.doc(offer.id).update({
      'requesterUids': FieldValue.arrayUnion([widget.currentUser.uid]),
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Referral request sent to insider @${offer.companyDomain}!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Employee Referral Board', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showOfferReferralModal,
        icon: const Icon(Icons.volunteer_activism_outlined, size: 18),
        label: const Text('Offer Referrals', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _col.orderBy('createdAt', descending: true).limit(40).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? const [];
          if (docs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  'No open employee referral offers yet.\nWork-verified insiders can offer warm referrals and review verified portfolios here!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                ),
              ),
            );
          }

          final offers = docs.map(ReferralOfferModel.fromDoc).toList();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: offers.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final o = offers[index];
              final requested = o.hasRequested(widget.currentUser.uid);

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
                        const Icon(Icons.verified_rounded, size: 16, color: Color(0xFF10B981)),
                        const SizedBox(width: 6),
                        Text('@${o.companyDomain}', style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 14)),
                        const Spacer(),
                        Text('${o.requesterUids.length} reqs', style: TextStyle(color: kPortfolioTextMuted, fontSize: 11.5)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Roles: ${o.rolesAccepting}', style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 14.5)),
                    Text('Insider: ${o.insiderName}', style: TextStyle(color: kPortfolioTextMuted, fontSize: 12)),
                    if (o.notes.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(o.notes, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13)),
                    ],
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: requested ? AppColors.surfaceVariant : kPortfolioAccent,
                          foregroundColor: requested
                              ? kPortfolioTextSecondary
                              : (AppColors.isDark ? const Color(0xFF141210) : Colors.white),
                        ),
                        onPressed: requested ? null : () => _requestReferral(o),
                        child: Text(requested ? 'Referral Requested ✓' : 'Request Verified Referral'),
                      ),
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
