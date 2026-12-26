import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/services/portfolio_sync_service.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/data/models/endorsement_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Two-tab modal sheet for Work-Email Verification and Peer Endorsements.
Future<void> showVerificationAndEndorsementsSheet({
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
      child: _VerificationAndEndorsementsBody(
        user: user,
        isCurrentUser: isCurrentUser,
        onShowSnack: onShowSnack,
      ),
    ),
  );
}

class _VerificationAndEndorsementsBody extends StatefulWidget {
  final UserModel user;
  final bool isCurrentUser;
  final Function(String, {required bool isError}) onShowSnack;

  const _VerificationAndEndorsementsBody({
    required this.user,
    required this.isCurrentUser,
    required this.onShowSnack,
  });

  @override
  State<_VerificationAndEndorsementsBody> createState() =>
      _VerificationAndEndorsementsBodyState();
}

class _VerificationAndEndorsementsBodyState
    extends State<_VerificationAndEndorsementsBody>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _workEmailCtrl = TextEditingController();
  final _projectSkillCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();

  String _relationship = 'Teammate';
  bool _verifying = false;
  bool _submittingEndorsement = false;
  String? _verifiedDomain;
  String? _verifyError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _verifiedDomain = widget.user.verifiedWorkDomain;
  }

  @override
  void dispose() {
    _tabController.dispose();
    _workEmailCtrl.dispose();
    _projectSkillCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _verifyWorkEmail() async {
    setState(() {
      _verifying = true;
      _verifyError = null;
    });
    try {
      final domain = WorkEmailVerifier.extractCorporateDomain(_workEmailCtrl.text);
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.uid)
          .set({
        'verifiedWorkDomain': domain,
        'isWorkVerified': true,
      }, SetOptions(merge: true));

      if (widget.user.websiteGenerated) {
        await PortfolioSyncService().syncUserPortfolio(widget.user.uid);
      }

      if (mounted) {
        setState(() {
          _verifiedDomain = domain;
          _verifying = false;
        });
        widget.onShowSnack('Workplace verified for @$domain!', isError: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _verifying = false;
          _verifyError = e.toString().replaceFirst('Invalid argument(s): ', '');
        });
      }
    }
  }

  Future<void> _submitEndorsement() async {
    final comment = _commentCtrl.text.trim();
    if (comment.length < 5) {
      widget.onShowSnack('Write at least 5 characters for your endorsement.', isError: true);
      return;
    }

    final current = FirebaseAuth.instance.currentUser;
    if (current == null) return;

    setState(() => _submittingEndorsement = true);
    try {
      final authorDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(current.uid)
          .get();
      final authorData = authorDoc.data() ?? {};

      final endorsement = EndorsementModel(
        id: '',
        authorUid: current.uid,
        authorName: (authorData['name'] as String?) ?? current.displayName ?? 'ConnectHub Member',
        authorHeadline: authorData['headline'] as String?,
        relationship: _relationship,
        projectOrSkill: _projectSkillCtrl.text.trim(),
        comment: comment,
      );

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.user.uid)
          .collection('endorsements')
          .add(endorsement.toMap());

      _commentCtrl.clear();
      _projectSkillCtrl.clear();
      if (mounted) {
        setState(() => _submittingEndorsement = false);
        widget.onShowSnack('Endorsement added!', isError: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _submittingEndorsement = false);
        widget.onShowSnack('Failed to submit endorsement: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.glassBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Trust, Verification & Endorsements',
              style: TextStyle(
                color: kPortfolioTextPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            TabBar(
              controller: _tabController,
              indicatorColor: kPortfolioAccent,
              labelColor: kPortfolioAccent,
              unselectedLabelColor: kPortfolioTextMuted,
              tabs: const [
                Tab(text: 'Workplace Badge'),
                Tab(text: 'Peer Endorsements'),
              ],
            ),
            const SizedBox(height: 14),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildVerificationTab(),
                  _buildEndorsementsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerificationTab() {
    final verified = _verifiedDomain != null && _verifiedDomain!.isNotEmpty;

    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: verified ? const Color(0xFF10B981) : AppColors.glassBorder,
            ),
          ),
          child: Row(
            children: [
              Icon(
                verified ? Icons.verified_rounded : Icons.verified_outlined,
                color: verified ? const Color(0xFF10B981) : kPortfolioTextMuted,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      verified ? 'Verified Workplace' : 'Not Yet Work-Verified',
                      style: TextStyle(
                        color: kPortfolioTextPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      verified
                          ? 'Verified domain: @$_verifiedDomain'
                          : 'Verify your corporate or university email to unlock a trust badge on your profile.',
                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (widget.isCurrentUser) ...[
          const SizedBox(height: 18),
          TextField(
            controller: _workEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(color: kPortfolioTextPrimary, fontSize: 14),
            decoration: InputDecoration(
              labelText: 'Work or University Email',
              hintText: 'you@company.com',
              labelStyle: TextStyle(color: kPortfolioTextSecondary),
              hintStyle: TextStyle(color: kPortfolioTextMuted),
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.glassBorder),
              ),
            ),
          ),
          if (_verifyError != null) ...[
            const SizedBox(height: 8),
            Text(_verifyError!, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 12.5)),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: kPortfolioAccent,
                foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _verifying ? null : _verifyWorkEmail,
              icon: const Icon(Icons.verified_user_outlined, size: 18),
              label: Text(
                _verifying ? 'Verifying...' : 'Verify Work Domain',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEndorsementsTab() {
    return ListView(
      children: [
        if (!widget.isCurrentUser) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Endorse ${widget.user.name}',
                  style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: ['Teammate', 'Manager', 'Client', 'Collaborator'].map((r) {
                    final selected = r == _relationship;
                    return ChoiceChip(
                      label: Text(r),
                      selected: selected,
                      onSelected: (_) => setState(() => _relationship = r),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _projectSkillCtrl,
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Project or skill (e.g. Flutter Architecture)',
                    hintStyle: TextStyle(color: kPortfolioTextMuted, fontSize: 13),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _commentCtrl,
                  maxLines: 3,
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: 'Share a brief endorsement of their work...',
                    hintStyle: TextStyle(color: kPortfolioTextMuted, fontSize: 13),
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPortfolioAccent,
                      foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                    ),
                    onPressed: _submittingEndorsement ? null : _submitEndorsement,
                    child: Text(_submittingEndorsement ? 'Submitting...' : 'Post Endorsement'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(widget.user.uid)
              .collection('endorsements')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final docs = snapshot.data?.docs ?? const [];
            if (docs.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Text(
                  'No peer endorsements yet.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextMuted, fontSize: 13.5),
                ),
              );
            }

            final items = docs.map(EndorsementModel.fromDoc).toList();
            return Column(
              children: items.map((e) {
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
                              e.authorName,
                              style: TextStyle(
                                color: kPortfolioTextPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Text(
                            e.relationship,
                            style: TextStyle(
                              color: kPortfolioAccent,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      if (e.projectOrSkill != null && e.projectOrSkill!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Endorsed for: ${e.projectOrSkill}',
                          style: TextStyle(color: kPortfolioTextMuted, fontSize: 12),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        e.comment,
                        style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13, height: 1.45),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
