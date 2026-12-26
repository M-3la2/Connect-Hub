import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:connecthub/core/config/portfolio_config.dart';
import 'package:connecthub/core/security/consent_and_audit_service.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/crm/data/models/crm_contact_model.dart';
import 'package:connecthub/features/mobile_ai/data/models/mobile_ai_models.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Module 7: Mobile-Native, Event-Native & AI-Native Workflows.
/// Covers Consent-Gated Voice-to-Portfolio Onboarding, NFC ConnectCard,
/// Business Card OCR Scanner → Career CRM, Private Event Voice Memo,
/// Inline Multi-Language Translation (EN/AR/FR/ES), and Smart Priority Digests.
class MobileAiWorkflowsView extends StatefulWidget {
  final UserModel user;

  const MobileAiWorkflowsView({super.key, required this.user});

  @override
  State<MobileAiWorkflowsView> createState() => _MobileAiWorkflowsViewState();
}

class _MobileAiWorkflowsViewState extends State<MobileAiWorkflowsView> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);
  final _ocrInputCtrl = TextEditingController(text: 'Tariq Hassan\nAcme Cloud Labs\ntariq@acmecloud.io');
  final _chatInputCtrl = TextEditingController(text: 'Hi! Are you available for a 30-minute architecture call next week?');
  String _targetLang = 'ar';
  String _digestFreq = 'daily';
  bool _quietHours = true;
  bool _voiceConsentGranted = false;

  @override
  void dispose() {
    _tabs.dispose();
    _ocrInputCtrl.dispose();
    _chatInputCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveOcrToCrm() async {
    final parsed = ParsedBusinessCard.parseRawOcrText(_ocrInputCtrl.text);
    if (parsed.name.isEmpty) return;
    final contact = CrmContactModel(
      id: '',
      name: parsed.name,
      role: 'Scanned Event Contact',
      company: parsed.company,
      tag: 'Peer',
      cadenceDays: 14,
      notes: 'Scanned email: ${parsed.email}',
      lastContactedAt: DateTime.now(),
    );
    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.user.uid)
        .collection('career_crm')
        .add(contact.toMap());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved "${parsed.name}" to your private Career CRM!')),
      );
    }
  }

  Future<void> _saveDigestPrefs() async {
    final prefs = DigestNotificationPrefs(
      frequency: _digestFreq,
      quietHoursRange: _quietHours ? '22:00–08:00' : 'Off',
    );
    await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.user.uid)
        .collection('preferences')
        .doc('notification_digest')
        .set(prefs.toMap(), SetOptions(merge: true));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Smart priority notification digest preferences saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final handle = widget.user.username?.trim().isNotEmpty == true ? widget.user.username!.trim() : widget.user.uid;
    final nfcUrl = PortfolioConfig.buildUrl(handle);
    final translation = InlineTranslationResult.translatePreview(
      text: _chatInputCtrl.text.trim(),
      targetLanguage: _targetLang,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Mobile, Event & AI Studio', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Voice & NFC'),
            Tab(text: 'Card OCR → CRM'),
            Tab(text: 'Chat Translate'),
            Tab(text: 'Smart Digests'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // Tab 1: Voice-to-Portfolio Consent + NFC ConnectCard + Private Event Memo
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
                    Text('Voice-to-Portfolio AI Onboarding (Consent-Gated)',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(
                      'Never fabricates employment history or credentials. All AI suggestions require your manual review before publishing.',
                      style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _voiceConsentGranted,
                      title: Text('I consent to optional voice transcription for profile drafts',
                          style: TextStyle(color: kPortfolioTextPrimary, fontSize: 12.5)),
                      onChanged: (v) async {
                        setState(() => _voiceConsentGranted = v);
                        await ConsentAndAuditService.recordConsent(
                          userId: widget.user.uid,
                          scope: 'ai_onboarding',
                          granted: v,
                          summary: 'Voice-to-portfolio onboarding consent toggled',
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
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
                    Text('NFC Tap-to-Share ConnectCard',
                        style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    SelectableText(nfcUrl, style: TextStyle(color: kPortfolioAccent, fontSize: 12.5)),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: nfcUrl));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('NFC NDEF URL payload copied! Write to any NTAG215 card.')),
                        );
                      },
                      icon: const Icon(Icons.nfc_rounded, size: 17),
                      label: const Text('Copy NFC NDEF Payload'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Tab 2: Physical Business Card & Badge OCR Review → Private Career CRM
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Paste or scan card text (human review required before saving to private Career CRM):',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
              const SizedBox(height: 8),
              TextField(
                controller: _ocrInputCtrl,
                maxLines: 4,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Extracted Card / Badge Text (Test Mode OCR)'),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: _saveOcrToCrm,
                icon: const Icon(Icons.contact_mail_rounded),
                label: const Text('Review & Save to Career CRM', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          // Tab 3: Inline Multi-Language Chat Translation (Preserving Original)
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _chatInputCtrl,
                maxLines: 2,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Original Message'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _targetLang,
                decoration: const InputDecoration(labelText: 'Target Language'),
                items: const [
                  DropdownMenuItem(value: 'ar', child: Text('Arabic (العربية)')),
                  DropdownMenuItem(value: 'en', child: Text('English')),
                  DropdownMenuItem(value: 'fr', child: Text('French (Français)')),
                  DropdownMenuItem(value: 'es', child: Text('Spanish (Español)')),
                ],
                onChanged: (v) => setState(() => _targetLang = v ?? 'ar'),
              ),
              const SizedBox(height: 12),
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
                    Text('Translated:', style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(translation.translatedText, style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5)),
                    const Divider(height: 18),
                    Text('Original preserved:', style: TextStyle(color: kPortfolioTextSecondary, fontSize: 11.5)),
                    Text(translation.originalText, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5)),
                  ],
                ),
              ),
            ],
          ),
          // Tab 4: Smart Priority Push Notification Digests
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _digestFreq,
                decoration: const InputDecoration(labelText: 'Digest Frequency'),
                items: const [
                  DropdownMenuItem(value: 'daily', child: Text('Daily Priority Digest')),
                  DropdownMenuItem(value: 'weekly', child: Text('Weekly Summary')),
                  DropdownMenuItem(value: 'off', child: Text('Off')),
                ],
                onChanged: (v) => setState(() => _digestFreq = v ?? 'daily'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _quietHours,
                title: Text('Enable Quiet Hours (22:00–08:00 local)', style: TextStyle(color: kPortfolioTextPrimary)),
                onChanged: (v) => setState(() => _quietHours = v),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kPortfolioAccent, foregroundColor: Colors.black),
                onPressed: _saveDigestPrefs,
                child: const Text('Save Digest Preferences', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
