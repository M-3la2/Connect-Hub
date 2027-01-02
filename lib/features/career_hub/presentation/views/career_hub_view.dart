import 'package:flutter/material.dart';
import 'package:connecthub/core/localization/app_locale_controller.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/billing/presentation/sheets/pro_checkout_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/ats_matcher_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/career_growth_hub_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/connect_card_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/github_import_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/interview_coach_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_analytics_inquiries_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_export_pdf_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_theme_picker_sheet.dart';
import 'package:connecthub/features/portfolio/services/profile_strength_service.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/trust_center/presentation/views/trust_privacy_center_view.dart';

/// Streamlined Single-Player Studio:
/// CV-to-Portfolio Website Generator (EN/AR) + AI Job-Hunt Pro (8 core tools).
class CareerHubView extends StatelessWidget {
  final UserModel user;
  final bool isCurrentUser;
  final Function(String, {required bool isError}) onShowSnack;

  const CareerHubView({
    super.key,
    required this.user,
    required this.isCurrentUser,
    required this.onShowSnack,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: AppLocaleController.locale,
      builder: (context, locale, _) {
        final isAr = locale.languageCode == 'ar';
        String tr(String key) => AppLocaleController.t(key, arabicOverride: isAr);

        return Directionality(
          textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.surface,
              title: Text(tr('career_hub'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              actions: [
                IconButton(
                  tooltip: tr('trust_center'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TrustPrivacyCenterView(user: user)),
                  ),
                  icon: Icon(Icons.verified_user_outlined, size: 20, color: kPortfolioAccent),
                ),
                TextButton.icon(
                  onPressed: AppLocaleController.toggleLanguage,
                  icon: Icon(Icons.translate, size: 18, color: kPortfolioAccent),
                  label: Text(
                    isAr ? 'EN' : 'العربية',
                    style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  isAr
                      ? 'استوديو البورتفوليو بالذكاء الاصطناعي ومدرب التوظيف — بدون أي تعقيد'
                      : 'Your focused CV-to-Portfolio Studio & AI Job-Hunt Coach',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13),
                ),
                const SizedBox(height: 14),
                _buildStrengthCard(),
                const SizedBox(height: 18),

                _sectionHeader(tr('sec_portfolio')),
                _grid([
                  _HubTile(
                    icon: Icons.palette_outlined,
                    color: const Color(0xFF6366F1),
                    label: tr('customize_theme'),
                    onTap: () => showPortfolioThemePickerSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.picture_as_pdf_outlined,
                    color: const Color(0xFFEC4899),
                    label: tr('export_pdf'),
                    onTap: () => showExportPdfSheet(
                      context: context,
                      user: user,
                      isCurrentUser: isCurrentUser,
                      onShowSnack: onShowSnack,
                      onGenerateWebsiteFirst: () {},
                    ),
                  ),
                  _HubTile(
                    icon: Icons.qr_code_2,
                    color: const Color(0xFFD4AF37),
                    label: tr('connect_card'),
                    onTap: () => showConnectCardSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.code,
                    color: const Color(0xFF8B5CF6),
                    label: tr('github_import'),
                    onTap: () => showGitHubImportSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.insights,
                    color: const Color(0xFF10B981),
                    label: tr('analytics'),
                    onTap: () => showPortfolioAnalyticsAndInquiriesSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                ]),

                const SizedBox(height: 20),
                _sectionHeader(tr('sec_ai')),
                _grid([
                  _HubTile(
                    icon: Icons.radar,
                    color: const Color(0xFF0EA5E9),
                    label: tr('ats_matcher'),
                    onTap: () => showAtsMatcherSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.record_voice_over_outlined,
                    color: const Color(0xFFEC4899),
                    label: tr('interview_coach'),
                    onTap: () => showInterviewCoachSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.trending_up,
                    color: const Color(0xFFF59E0B),
                    label: tr('growth_hub'),
                    onTap: () => showCareerGrowthHubSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                ]),

                const SizedBox(height: 22),
                _buildProBanner(context, isAr),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStrengthCard() {
    final report = ProfileStrengthService.evaluate(user);
    final nextTip = report.missingSteps.isNotEmpty
        ? 'Next step: ${report.missingSteps.first.label}'
        : 'All-Star Portfolio unlocked!';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Portfolio Strength: ${report.level}',
                style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const Spacer(),
              Text(
                '${report.percent}%',
                style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: report.percent / 100,
            minHeight: 7,
            borderRadius: BorderRadius.circular(8),
            color: kPortfolioAccent,
            backgroundColor: AppColors.surfaceVariant,
          ),
          const SizedBox(height: 6),
          Text(nextTip, style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildProBanner(BuildContext context, bool isAr) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kPortfolioAccent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAr ? 'باقة Job-Hunt Pro — \$7/شهر أو \$19 دفعة واحدة' : 'Job-Hunt Pro — \$7/mo or \$19 One-Time',
            style: TextStyle(color: kPortfolioAccent, fontWeight: FontWeight.w800, fontSize: 14.5),
          ),
          const SizedBox(height: 6),
          Text(
            isAr
                ? 'افتح القوالب الأربعة، إزالة العلامة المائية، ومطابقة ATS ومدرب المقابلات بالذكاء الاصطناعي بدون حدود.'
                : 'Unlock all 4 portfolio themes, watermark removal, unlimited ATS Job Matcher scans, and AI Mock Interviews.',
            style: TextStyle(color: kPortfolioTextSecondary, fontSize: 12.5),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPortfolioAccent,
              foregroundColor: Colors.black,
            ),
            onPressed: () => showProCheckoutSheet(
              context: context,
              uid: user.uid,
              email: user.email,
              fullName: user.name,
            ),
            icon: const Icon(Icons.lock_open, size: 17),
            label: Text(
              isAr ? 'اشترك الآن (Paymob / فوري / Stripe)' : 'Upgrade (Stripe USD / Paymob EGP)',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(color: kPortfolioTextPrimary, fontSize: 15, fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _grid(List<_HubTile> tiles) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.35,
      children: tiles,
    );
  }
}

class _HubTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _HubTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: kPortfolioTextPrimary, fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
