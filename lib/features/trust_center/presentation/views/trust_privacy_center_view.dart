import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connecthub/core/adapters/provider_adapters.dart';
import 'package:connecthub/core/security/consent_and_audit_service.dart';
import 'package:connecthub/core/services/demo_data_seeder_service.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Unified Trust, Privacy, Integrations & Demo Seeder Center.
class TrustPrivacyCenterView extends StatefulWidget {
  final UserModel user;

  const TrustPrivacyCenterView({super.key, required this.user});

  @override
  State<TrustPrivacyCenterView> createState() => _TrustPrivacyCenterViewState();
}

class _TrustPrivacyCenterViewState extends State<TrustPrivacyCenterView> {
  bool _seeding = false;

  Future<void> _exportPortableData() async {
    final jsonText = ConsentAndAuditService.buildPortableExportJson(
      uid: widget.user.uid,
      name: widget.user.name,
      email: widget.user.email,
      profileData: {
        'headline': widget.user.headline,
        'bio': widget.user.bio,
        'location': widget.user.location,
        'skills': widget.user.skills,
        'availabilityStatus': widget.user.availabilityStatus,
        'timezoneLabel': widget.user.timezoneLabel,
        'sponsorUrl': widget.user.sponsorUrl,
      },
    );
    await Clipboard.setData(ClipboardData(text: jsonText));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Portable JSON data export copied to clipboard!')),
      );
    }
  }

  Future<void> _runDemoSeeder() async {
    setState(() => _seeding = true);
    try {
      final count = await DemoDataSeederService.seedAll(
        ownerUid: widget.user.uid,
        ownerName: widget.user.name,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Loaded $count fictional demo items across ConnectHub!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Demo seed failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final adapters = ProviderAdapterRegistry.all;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Trust, Privacy & Integrations', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Data Portability & Demo Seeder
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Data Ownership & Demo Mode',
                    style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 6),
                Text(
                  'Export your portable profile JSON anytime, or load clearly labeled fictional demo data to explore all modules.',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                      onPressed: _exportPortableData,
                      icon: const Icon(Icons.download_rounded, size: 17),
                      label: const Text('Export My Data (JSON)', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    OutlinedButton.icon(
                      onPressed: _seeding ? null : _runDemoSeeder,
                      icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
                      label: Text(_seeding ? 'Loading...' : 'Load Fictional Demo Data'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          Text('External Provider Adapters',
              style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 8),
          ...adapters.map((a) => Container(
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
                          child: Text(a.name,
                              style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                          decoration: BoxDecoration(
                            color: (a.isProduction ? const Color(0xFF10B981) : Colors.amber)
                                .withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            a.badgeLabel,
                            style: TextStyle(
                              color: a.isProduction ? const Color(0xFF10B981) : Colors.amber,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${a.category} · Env: ${a.envVarHint}',
                        style: TextStyle(color: kPortfolioAccent, fontSize: 11.5, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(a.setupInstructions, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                  ],
                ),
              )),

          const SizedBox(height: 16),
          Text('Your Recorded Consents',
              style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 8),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(widget.user.uid)
                .collection('consent_records')
                .orderBy('recordedAt', descending: true)
                .limit(15)
                .snapshots(),
            builder: (context, snap) {
              final docs = snap.data?.docs ?? [];
              if (docs.isEmpty) {
                return Text(
                  'No recording, AI onboarding, or multi-apply consents recorded yet.',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                );
              }
              return Column(
                children: docs.map((d) {
                  final rec = ConsentRecord.fromMap(d.data(), d.id);
                  return ListTile(
                    tileColor: AppColors.card,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    title: Text('${rec.scope} · ${rec.granted ? 'Granted' : 'Revoked'}',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700, fontSize: 13.5)),
                    subtitle: Text(rec.summary, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
