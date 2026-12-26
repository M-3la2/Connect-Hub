import 'package:flutter/material.dart';
import 'package:connecthub/core/localization/app_locale_controller.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/articles/presentation/views/articles_view.dart';
import 'package:connecthub/features/assessments/presentation/views/skill_assessment_view.dart';
import 'package:connecthub/features/bounties/presentation/views/bounties_view.dart';
import 'package:connecthub/features/campus/presentation/views/alumni_hub_view.dart';
import 'package:connecthub/features/challenges/presentation/views/daily_challenge_view.dart';
import 'package:connecthub/features/compensation/presentation/views/comp_comparator_view.dart';
import 'package:connecthub/features/events/presentation/views/events_view.dart';
import 'package:connecthub/features/freelance/presentation/widgets/invoice_generator_sheet.dart';
import 'package:connecthub/features/hackathons/presentation/views/team_finder_view.dart';
import 'package:connecthub/features/jobs/presentation/views/application_tracker_view.dart';
import 'package:connecthub/features/jobs/presentation/views/jobs_board_view.dart';
import 'package:connecthub/features/mentorship/presentation/views/mentorship_view.dart';
import 'package:connecthub/features/credentials/presentation/views/credential_wallet_view.dart';
import 'package:connecthub/features/crm/presentation/views/career_crm_view.dart';
import 'package:connecthub/features/estimator/presentation/views/scope_estimator_view.dart';
import 'package:connecthub/features/priority_dm/presentation/views/priority_dm_view.dart';
import 'package:connecthub/features/scheduling/presentation/views/booking_scheduler_view.dart';
import 'package:connecthub/features/speaking/presentation/views/speaker_kit_view.dart';
import 'package:connecthub/features/testimonials/presentation/views/testimonials_view.dart';
import 'package:connecthub/features/traction/presentation/views/mrr_leaderboard_view.dart';
import 'package:connecthub/features/uses_stack/presentation/views/uses_stack_view.dart';
import 'package:connecthub/features/ats_suite/presentation/views/recruiter_ats_suite_view.dart';
import 'package:connecthub/features/creator_economy/presentation/views/creator_economy_hub_view.dart';
import 'package:connecthub/features/design_studio/presentation/views/design_studio_view.dart';
import 'package:connecthub/features/dev_proof/presentation/views/dev_proof_studio_view.dart';
import 'package:connecthub/features/freelance_ops/presentation/views/freelance_ops_hub_view.dart';
import 'package:connecthub/features/mobile_ai/presentation/views/mobile_ai_workflows_view.dart';
import 'package:connecthub/features/social_suite/presentation/views/audio_rooms_view.dart';
import 'package:connecthub/features/social_suite/presentation/views/company_pages_view.dart';
import 'package:connecthub/features/social_suite/presentation/views/inmail_and_flex_view.dart';
import 'package:connecthub/features/recruiter/presentation/views/recruiter_shortlist_view.dart';
import 'package:connecthub/features/skill_trees/presentation/views/skill_trees_view.dart';
import 'package:connecthub/features/startups/presentation/views/startups_directory_view.dart';
import 'package:connecthub/features/launchpad/presentation/views/launchpad_view.dart';
import 'package:connecthub/features/lounge/presentation/views/company_lounge_view.dart';
import 'package:connecthub/features/milestones/presentation/views/milestones_feed_view.dart';
import 'package:connecthub/features/networking/presentation/views/smart_match_view.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/ats_matcher_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/availability_and_sponsor_sheet.dart';
import 'package:connecthub/features/portfolio/services/profile_strength_service.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/career_growth_hub_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/connect_card_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/github_import_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/interview_coach_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_analytics_inquiries_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_export_pdf_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_seo_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_theme_picker_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/outreach_generator_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/now_status_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/service_packages_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/verification_and_endorsements_sheet.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/referrals/presentation/views/referrals_view.dart';
import 'package:connecthub/features/squads/presentation/views/squads_view.dart';
import 'package:connecthub/features/storefront/presentation/views/storefront_view.dart';
import 'package:connecthub/features/trust_center/presentation/views/trust_privacy_center_view.dart';

/// Unified, role-adaptive Career Hub dashboard organizing all ConnectHub
/// portfolio, AI, community, and hiring tools with instant search and EN/AR RTL switching.
class CareerHubView extends StatefulWidget {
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
  State<CareerHubView> createState() => _CareerHubViewState();
}

class _CareerHubViewState extends State<CareerHubView> {
  static const List<String> _roles = [
    'All',
    'Job Seeker',
    'Developer',
    'Freelancer',
    'Recruiter',
    'Creator',
  ];

  String _selectedRole = 'All';
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  UserModel get user => widget.user;
  bool get isCurrentUser => widget.isCurrentUser;
  Function(String, {required bool isError}) get onShowSnack => widget.onShowSnack;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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
                  icon: Icon(Icons.translate_rounded, size: 18, color: kPortfolioAccent),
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
                  tr('career_hub_sub'),
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
                  style: TextStyle(color: kPortfolioTextPrimary, fontSize: 13.5),
                  decoration: InputDecoration(
                    hintText: isAr ? 'ابحث في جميع الأدوات...' : 'Search 50+ tools...',
                    hintStyle: TextStyle(color: kPortfolioTextSecondary),
                    prefixIcon: Icon(Icons.search_rounded, size: 19, color: kPortfolioTextSecondary),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: AppColors.glassBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _roles.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final r = _roles[i];
                      return ChoiceChip(
                        label: Text(r, style: const TextStyle(fontSize: 12)),
                        selected: _selectedRole == r,
                        onSelected: (_) => setState(() => _selectedRole = r),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                _buildStrengthCard(context),
                const SizedBox(height: 18),

                ..._buildFilteredSection(tr('sec_portfolio'), {'Developer', 'Freelancer', 'Creator', 'Job Seeker'}, [
                  _HubTile(
                    icon: Icons.palette_outlined,
                    color: const Color(0xFF6366F1),
                    label: tr('customize_theme'),
                    onTap: () => showPortfolioThemePickerSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.insights_rounded,
                    color: const Color(0xFF10B981),
                    label: tr('analytics'),
                    onTap: () => showPortfolioAnalyticsAndInquiriesSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.qr_code_2_rounded,
                    color: const Color(0xFFD4AF37),
                    label: tr('connect_card'),
                    onTap: () => showConnectCardSheet(context: context, user: user, onShowSnack: onShowSnack),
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
                    icon: Icons.code_rounded,
                    color: const Color(0xFF8B5CF6),
                    label: tr('github_import'),
                    onTap: () => showGitHubImportSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.article_outlined,
                    color: const Color(0xFF0EA5E9),
                    label: tr('blog'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ArticlesView(user: user, isCurrentUser: isCurrentUser)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.travel_explore_rounded,
                    color: const Color(0xFF14B8A6),
                    label: tr('seo_studio'),
                    onTap: () => showPortfolioSeoSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.shopping_bag_outlined,
                    color: const Color(0xFFF97316),
                    label: tr('storefront'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => StorefrontView(user: user, isCurrentUser: isCurrentUser)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.bolt_rounded,
                    color: const Color(0xFF10B981),
                    label: tr('now_status'),
                    onTap: () => showNowStatusSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.receipt_long_rounded,
                    color: const Color(0xFF3B82F6),
                    label: tr('invoice_pdf'),
                    onTap: () => showInvoiceGeneratorSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.favorite_outline_rounded,
                    color: const Color(0xFFEC4899),
                    label: tr('availability_sponsor'),
                    onTap: () => showAvailabilityAndSponsorSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.format_quote_rounded,
                    color: const Color(0xFF10B981),
                    label: tr('testimonials'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => TestimonialsView(user: user, isCurrentUser: isCurrentUser)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.verified_user_outlined,
                    color: const Color(0xFF6366F1),
                    label: tr('credential_wallet'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CredentialWalletView(user: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.calculate_outlined,
                    color: const Color(0xFFF59E0B),
                    label: tr('scope_estimator'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ScopeEstimatorView(user: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.devices_other_rounded,
                    color: const Color(0xFF0EA5E9),
                    label: tr('uses_stack'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => UsesStackView(user: user, isCurrentUser: isCurrentUser)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.mic_external_on_rounded,
                    color: const Color(0xFF8B5CF6),
                    label: tr('speaker_kit'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SpeakerKitView(user: user, isCurrentUser: isCurrentUser)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.design_services_rounded,
                    color: const Color(0xFFEC4899),
                    label: tr('design_studio'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => DesignStudioView(user: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.terminal_rounded,
                    color: const Color(0xFF10B981),
                    label: tr('dev_proof'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => DevProofStudioView(currentUser: user)),
                    ),
                  ),
                ]),

                const SizedBox(height: 18),
                ..._buildFilteredSection(tr('sec_ai'), {'Job Seeker', 'Developer', 'Freelancer'}, [
                  _HubTile(
                    icon: Icons.radar_rounded,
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
                    icon: Icons.trending_up_rounded,
                    color: const Color(0xFFF59E0B),
                    label: tr('growth_hub'),
                    onTap: () => showCareerGrowthHubSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.send_time_extension_rounded,
                    color: const Color(0xFF6366F1),
                    label: tr('outreach'),
                    onTap: () => showOutreachGeneratorSheet(context: context, user: user, onShowSnack: onShowSnack),
                  ),
                  _HubTile(
                    icon: Icons.nfc_rounded,
                    color: const Color(0xFF14B8A6),
                    label: tr('mobile_ai'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => MobileAiWorkflowsView(user: user)),
                    ),
                  ),
                ]),

                const SizedBox(height: 18),
                ..._buildFilteredSection(tr('sec_community'), {'Developer', 'Creator', 'Job Seeker'}, [
                  _HubTile(
                    icon: Icons.rocket_launch_outlined,
                    color: const Color(0xFFF97316),
                    label: tr('launchpad'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => LaunchpadView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.groups_outlined,
                    color: const Color(0xFF6366F1),
                    label: tr('squads'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SquadsView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.handshake_outlined,
                    color: const Color(0xFF8B5CF6),
                    label: tr('team_finder'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => TeamFinderView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.auto_awesome_rounded,
                    color: const Color(0xFF14B8A6),
                    label: tr('smart_match'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SmartMatchView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.shield_outlined,
                    color: const Color(0xFF10B981),
                    label: tr('company_lounge'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CompanyLoungeView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.event_available_rounded,
                    color: const Color(0xFFEC4899),
                    label: tr('events'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => EventsView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.local_fire_department_rounded,
                    color: const Color(0xFFF97316),
                    label: tr('daily_challenge'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => DailyChallengeView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.school_rounded,
                    color: const Color(0xFF6366F1),
                    label: tr('alumni_hub'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => AlumniHubView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.flag_rounded,
                    color: const Color(0xFF10B981),
                    label: tr('milestones'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => MilestonesFeedView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.leaderboard_rounded,
                    color: const Color(0xFF22C55E),
                    label: tr('mrr_traction'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => MrrLeaderboardView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.spatial_audio_off_rounded,
                    color: const Color(0xFFF97316),
                    label: tr('audio_rooms'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => AudioRoomsView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.business_rounded,
                    color: const Color(0xFF0EA5E9),
                    label: tr('company_pages'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CompanyPagesView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.podcasts_rounded,
                    color: const Color(0xFF8B5CF6),
                    label: tr('creator_economy'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CreatorEconomyHubView(user: user)),
                    ),
                  ),
                ]),

                const SizedBox(height: 18),
                ..._buildFilteredSection(tr('sec_jobs'), {'Job Seeker', 'Recruiter', 'Freelancer'}, [
                  _HubTile(
                    icon: Icons.work_history_outlined,
                    color: const Color(0xFF22C55E),
                    label: tr('jobs_board'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => JobsBoardView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.calendar_month_outlined,
                    color: const Color(0xFF14B8A6),
                    label: tr('services'),
                    onTap: () => showServicePackagesSheet(
                      context: context,
                      user: user,
                      isCurrentUser: isCurrentUser,
                      onShowSnack: onShowSnack,
                    ),
                  ),
                  _HubTile(
                    icon: Icons.workspace_premium_outlined,
                    color: const Color(0xFFD4AF37),
                    label: tr('assessments'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SkillAssessmentView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.verified_outlined,
                    color: const Color(0xFF10B981),
                    label: tr('verification'),
                    onTap: () => showVerificationAndEndorsementsSheet(
                      context: context,
                      user: user,
                      isCurrentUser: isCurrentUser,
                      onShowSnack: onShowSnack,
                    ),
                  ),
                  _HubTile(
                    icon: Icons.monetization_on_outlined,
                    color: const Color(0xFF10B981),
                    label: tr('bounties'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => BountiesView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.view_kanban_outlined,
                    color: const Color(0xFF3B82F6),
                    label: tr('app_tracker'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ApplicationTrackerView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.account_tree_outlined,
                    color: const Color(0xFF8B5CF6),
                    label: tr('skill_trees'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SkillTreesView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.storefront_rounded,
                    color: const Color(0xFFF59E0B),
                    label: tr('startups'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => StartupsDirectoryView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.compare_arrows_rounded,
                    color: const Color(0xFF0EA5E9),
                    label: tr('shortlists'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => RecruiterShortlistView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.volunteer_activism_outlined,
                    color: const Color(0xFF10B981),
                    label: tr('referrals'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ReferralsView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.supervisor_account_rounded,
                    color: const Color(0xFF6366F1),
                    label: tr('mentorship'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => MentorshipView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.compare_rounded,
                    color: const Color(0xFFF59E0B),
                    label: tr('comp_comparator'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CompComparatorView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.schedule_send_rounded,
                    color: const Color(0xFF14B8A6),
                    label: tr('booking_links'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => BookingSchedulerView(user: user, isCurrentUser: isCurrentUser)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.mark_chat_unread_outlined,
                    color: const Color(0xFFEC4899),
                    label: tr('priority_dm'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => PriorityDmView(user: user, isCurrentUser: isCurrentUser)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.contacts_outlined,
                    color: const Color(0xFF3B82F6),
                    label: tr('career_crm'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CareerCrmView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.mail_lock_outlined,
                    color: const Color(0xFF6366F1),
                    label: tr('social_pro'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => InMailAndFlexView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.account_balance_wallet_outlined,
                    color: const Color(0xFF10B981),
                    label: tr('freelance_ops'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => FreelanceOpsHubView(user: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.fact_check_outlined,
                    color: const Color(0xFFF59E0B),
                    label: tr('ats_suite'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => RecruiterAtsSuiteView(currentUser: user)),
                    ),
                  ),
                  _HubTile(
                    icon: Icons.admin_panel_settings_outlined,
                    color: const Color(0xFF14B8A6),
                    label: tr('trust_center'),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => TrustPrivacyCenterView(user: user)),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStrengthCard(BuildContext context) {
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

  List<Widget> _buildFilteredSection(
    String title,
    Set<String> sectionRoles,
    List<_HubTile> tiles,
  ) {
    final roleMatch = _selectedRole == 'All' || sectionRoles.contains(_selectedRole);
    if (!roleMatch) return const [];
    final matched = _searchQuery.isEmpty
        ? tiles
        : tiles.where((t) => t.label.toLowerCase().contains(_searchQuery)).toList();
    if (matched.isEmpty) return const [];
    return [
      _sectionHeader(title),
      _grid(matched),
    ];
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
