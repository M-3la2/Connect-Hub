import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/glass_form_widgets.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/contact_card.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_delete_website_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_export_pdf_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_generate_website_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_theme_picker_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/portfolio_analytics_inquiries_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/ats_matcher_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/github_import_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/verification_and_endorsements_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/connect_card_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/service_packages_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/interview_coach_sheet.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/sheets/career_growth_hub_sheet.dart';
import 'package:connecthub/features/launchpad/presentation/views/launchpad_view.dart';
import 'package:connecthub/features/squads/presentation/views/squads_view.dart';
import 'package:connecthub/features/jobs/presentation/views/jobs_board_view.dart';
import 'package:connecthub/features/hackathons/presentation/views/team_finder_view.dart';
import 'package:connecthub/features/articles/presentation/views/articles_view.dart';
import 'package:connecthub/features/career_hub/presentation/views/career_hub_view.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Portfolio Actions Bottom Sheet & Dialog Handlers
// ─────────────────────────────────────────────────────────────────────────────
class PortfolioActionsSheet {
  static void showMoreSheet({
    required BuildContext context,
    required UserModel? user,
    required bool isCurrentUser,
    required VoidCallback? onSwitchToSocial,
    required Function(String, {required bool isError}) onShowSnack,
  }) {
    if (user == null) return;
    final hasWebsite = user.websiteGenerated &&
        (user.websiteUrl != null && user.websiteUrl!.trim().isNotEmpty);

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.glassBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Portfolio Actions',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                    ),
                  ),
                  if (hasWebsite)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_rounded, color: Color(0xFF22C55E), size: 12),
                          SizedBox(width: 4),
                          Text(
                            'Website Live',
                            style: TextStyle(color: Color(0xFF22C55E), fontSize: 11.5, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              if (isCurrentUser) ...[
                // 0. Open Unified Career Hub (All 25+ Tools • EN / العربية)
                MenuActionTile(
                  icon: Icons.dashboard_customize_rounded,
                  iconColor: const Color(0xFFD4AF37),
                  title: 'Open Career Hub (All Tools • EN/AR)',
                  subtitle: 'Portfolio Studio, AI Suite, Launchpad, Squads, Jobs & Assessments',
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CareerHubView(
                          user: user,
                          isCurrentUser: isCurrentUser,
                          onShowSnack: onShowSnack,
                        ),
                      ),
                    );
                  },
                ),

                // 1. Generate Website (only if NOT generated yet)
                if (!hasWebsite)
                  MenuActionTile(
                    icon: Icons.auto_awesome_rounded,
                    iconColor: kPortfolioAccent,
                    title: 'Generate Website',
                    subtitle: 'Publish your live glass portfolio web page',
                    onTap: () {
                      Navigator.pop(ctx);
                      openGenerateWebsiteSheet(
                        context: context,
                        user: user,
                        isCurrentUser: isCurrentUser,
                        isUpdate: false,
                        onShowSnack: onShowSnack,
                      );
                    },
                  ),

                // 2. Update Website (with "Website needs update" tag)
                if (hasWebsite) ...[
                  MenuActionTile(
                    icon: Icons.refresh_rounded,
                    iconColor: const Color(0xFFF59E0B),
                    title: 'Update Website',
                    subtitle: 'Sync latest edits to your live website',
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.35)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, color: Color(0xFFF59E0B), size: 6),
                          SizedBox(width: 4),
                          Text(
                            'Needs update',
                            style: TextStyle(color: Color(0xFFF59E0B), fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      openGenerateWebsiteSheet(
                        context: context,
                        user: user,
                        isCurrentUser: isCurrentUser,
                        isUpdate: true,
                        onShowSnack: onShowSnack,
                      );
                    },
                  ),
                  MenuActionTile(
                    icon: Icons.open_in_browser_rounded,
                    iconColor: kPortfolioAccent,
                    title: 'Open Website',
                    subtitle: user.websiteUrl!,
                    onTap: () {
                      Navigator.pop(ctx);
                      ContactCard.launchUrlSafe(context, user.websiteUrl!);
                    },
                  ),
                  MenuActionTile(
                    icon: Icons.copy_rounded,
                    iconColor: const Color(0xFFA855F7),
                    title: 'Copy Website Link',
                    subtitle: 'Copy live portfolio URL to clipboard',
                    onTap: () {
                      Navigator.pop(ctx);
                      Clipboard.setData(ClipboardData(text: user.websiteUrl!));
                      onShowSnack('Website link copied to clipboard!', isError: false);
                    },
                  ),
                ],

                // 3. Customize Web Theme
                MenuActionTile(
                  icon: Icons.palette_outlined,
                  iconColor: const Color(0xFF6366F1),
                  title: 'Customize Web Theme',
                  subtitle: 'Switch between Titanium, Obsidian, Bento & Terminal',
                  onTap: () {
                    Navigator.pop(ctx);
                    showPortfolioThemePickerSheet(
                      context: context,
                      user: user,
                      onShowSnack: onShowSnack,
                    );
                  },
                ),

                // 4. Analytics & Inquiries
                MenuActionTile(
                  icon: Icons.insights_rounded,
                  iconColor: const Color(0xFF10B981),
                  title: 'Analytics & Inquiries',
                  subtitle: 'View visitor stats and Hire Me / Coffee Chat messages',
                  onTap: () {
                    Navigator.pop(ctx);
                    showPortfolioAnalyticsAndInquiriesSheet(
                      context: context,
                      user: user,
                      onShowSnack: onShowSnack,
                    );
                  },
                ),

                // 5. AI ATS Job Matcher & Skill-Gap Coach
                MenuActionTile(
                  icon: Icons.radar_rounded,
                  iconColor: const Color(0xFF0EA5E9),
                  title: 'AI ATS Job Matcher',
                  subtitle: 'Score your portfolio vs. a job description & draft cover letter',
                  onTap: () {
                    Navigator.pop(ctx);
                    showAtsMatcherSheet(
                      context: context,
                      user: user,
                      onShowSnack: onShowSnack,
                    );
                  },
                ),

                // 6. Import Projects from GitHub
                MenuActionTile(
                  icon: Icons.code_rounded,
                  iconColor: const Color(0xFF8B5CF6),
                  title: 'Import from GitHub',
                  subtitle: 'Auto-import public repositories & tech stacks',
                  onTap: () {
                    Navigator.pop(ctx);
                    showGitHubImportSheet(
                      context: context,
                      user: user,
                      onShowSnack: onShowSnack,
                    );
                  },
                ),

                // 7. Weekly Project Launchpad
                MenuActionTile(
                  icon: Icons.rocket_launch_outlined,
                  iconColor: const Color(0xFFF97316),
                  title: 'Weekly Project Launchpad',
                  subtitle: 'Launch projects, get upvotes & win weekly badges',
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => LaunchpadView(currentUser: user),
                      ),
                    );
                  },
                ),

                // 8. Verification & Peer Endorsements
                MenuActionTile(
                  icon: Icons.verified_outlined,
                  iconColor: const Color(0xFF10B981),
                  title: 'Verification & Endorsements',
                  subtitle: 'Verify your work email & view peer endorsements',
                  onTap: () {
                    Navigator.pop(ctx);
                    showVerificationAndEndorsementsSheet(
                      context: context,
                      user: user,
                      isCurrentUser: isCurrentUser,
                      onShowSnack: onShowSnack,
                    );
                  },
                ),

                // 9. Shareable ConnectCard + QR
                MenuActionTile(
                  icon: Icons.qr_code_2_rounded,
                  iconColor: const Color(0xFFD4AF37),
                  title: 'Shareable ConnectCard',
                  subtitle: 'Export verified builder card + QR code PNG',
                  onTap: () {
                    Navigator.pop(ctx);
                    showConnectCardSheet(
                      context: context,
                      user: user,
                      onShowSnack: onShowSnack,
                    );
                  },
                ),

                // 10. 1:1 Mentorship & Service Packages
                MenuActionTile(
                  icon: Icons.calendar_month_outlined,
                  iconColor: const Color(0xFF14B8A6),
                  title: 'Mentorship & Services',
                  subtitle: 'Publish 1:1 calls, code reviews & freelance packages',
                  onTap: () {
                    Navigator.pop(ctx);
                    showServicePackagesSheet(
                      context: context,
                      user: user,
                      isCurrentUser: isCurrentUser,
                      onShowSnack: onShowSnack,
                    );
                  },
                ),

                // 11. Topic Squads
                MenuActionTile(
                  icon: Icons.groups_outlined,
                  iconColor: const Color(0xFF6366F1),
                  title: 'Topic Squads',
                  subtitle: 'Join niche builder communities & discussions',
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SquadsView(currentUser: user)),
                    );
                  },
                ),

                // 12. Startup Jobs Board
                MenuActionTile(
                  icon: Icons.work_history_outlined,
                  iconColor: const Color(0xFF22C55E),
                  title: 'Startup Jobs Board',
                  subtitle: 'Transparent salary/equity roles + 1-click verified apply',
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => JobsBoardView(currentUser: user)),
                    );
                  },
                ),

                // 13. AI Mock Interview Coach
                MenuActionTile(
                  icon: Icons.record_voice_over_outlined,
                  iconColor: const Color(0xFFEC4899),
                  title: 'AI Mock Interview Coach',
                  subtitle: 'Practice project-grounded technical & STAR interviews',
                  onTap: () {
                    Navigator.pop(ctx);
                    showInterviewCoachSheet(
                      context: context,
                      user: user,
                      onShowSnack: onShowSnack,
                    );
                  },
                ),

                // 14. Career Growth Hub (Builder Score, Salary Coach, 12-Week Roadmap)
                MenuActionTile(
                  icon: Icons.trending_up_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  title: 'Career Growth Hub',
                  subtitle: 'Builder Score, Salary Negotiation & 12-Week Roadmap',
                  onTap: () {
                    Navigator.pop(ctx);
                    showCareerGrowthHubSheet(
                      context: context,
                      user: user,
                      onShowSnack: onShowSnack,
                    );
                  },
                ),

                // 15. Tech Blog & Newsletter
                MenuActionTile(
                  icon: Icons.article_outlined,
                  iconColor: const Color(0xFF0EA5E9),
                  title: 'Tech Blog & Newsletter',
                  subtitle: 'Publish engineering articles & grow subscribers',
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ArticlesView(user: user, isCurrentUser: isCurrentUser),
                      ),
                    );
                  },
                ),

                // 16. Hackathon & Co-Founder Team Finder
                MenuActionTile(
                  icon: Icons.handshake_outlined,
                  iconColor: const Color(0xFF8B5CF6),
                  title: 'Hackathon & Team Finder',
                  subtitle: 'Match with builders for hackathons & startup MVPs',
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => TeamFinderView(currentUser: user)),
                    );
                  },
                ),

                // 5. Share Portfolio
                MenuActionTile(
                  icon: Icons.share_outlined,
                  iconColor: kPortfolioAccent,
                  title: 'Share Portfolio',
                  subtitle: 'Share your public portfolio link',
                  onTap: () {
                    Navigator.pop(ctx);
                    sharePortfolio(context, user, onShowSnack);
                  },
                ),

                // 6. Export ATS PDF
                MenuActionTile(
                  icon: Icons.picture_as_pdf_outlined,
                  iconColor: const Color(0xFFEC4899),
                  title: 'Export ATS PDF',
                  subtitle: 'Generate a clean ATS-friendly resume PDF',
                  onTap: () {
                    Navigator.pop(ctx);
                    exportPdf(context, user, isCurrentUser, onShowSnack);
                  },
                ),

                // 5. Delete Website (only if generated)
                if (hasWebsite)
                  MenuActionTile(
                    icon: Icons.delete_outline_rounded,
                    iconColor: const Color(0xFFEF4444),
                    title: 'Delete Website',
                    titleColor: const Color(0xFFEF4444),
                    subtitle: 'Unpublish and take down your website',
                    onTap: () {
                      Navigator.pop(ctx);
                      confirmDeleteWebsite(context, user, onShowSnack);
                    },
                  ),
              ],

              if (onSwitchToSocial != null) ...[
                const Divider(color: Color(0x1AFFFFFF), height: 16),
                MenuActionTile(
                  icon: Icons.people_outline_rounded,
                  iconColor: kPortfolioTextMuted,
                  title: 'Switch to Social Profile',
                  onTap: () {
                    Navigator.pop(ctx);
                    onSwitchToSocial();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static void openGenerateWebsiteSheet({
    required BuildContext context,
    required UserModel user,
    required bool isCurrentUser,
    required bool isUpdate,
    required Function(String, {required bool isError}) onShowSnack,
  }) {
    showGenerateWebsiteSheet(
      context: context,
      user: user,
      isCurrentUser: isCurrentUser,
      isUpdate: isUpdate,
      onShowSnack: onShowSnack,
    );
  }

  static void confirmDeleteWebsite(
    BuildContext context,
    UserModel user,
    Function(String, {required bool isError}) onShowSnack,
  ) {
    showDeleteWebsiteSheet(context, user, onShowSnack);
  }

  static void sharePortfolio(
    BuildContext context,
    UserModel user,
    Function(String, {required bool isError}) onShowSnack,
  ) {
    final hasWebsite = user.websiteGenerated && (user.websiteUrl != null && user.websiteUrl!.isNotEmpty);
    final link = hasWebsite ? user.websiteUrl! : 'Check out ${user.name}\'s portfolio on ConnectHub!';
    final shareText = 'Check out ${user.name}\'s Portfolio: $link';
    try {
      SharePlus.instance.share(ShareParams(text: shareText));
    } catch (_) {
      Clipboard.setData(ClipboardData(text: shareText));
      onShowSnack('Portfolio link copied to clipboard!', isError: false);
    }
  }

  static void exportPdf(
    BuildContext context,
    UserModel user,
    bool isCurrentUser,
    Function(String, {required bool isError}) onShowSnack,
  ) {
    showExportPdfSheet(
      context: context,
      user: user,
      isCurrentUser: isCurrentUser,
      onShowSnack: onShowSnack,
      onGenerateWebsiteFirst: () {
        openGenerateWebsiteSheet(
          context: context,
          user: user,
          isCurrentUser: isCurrentUser,
          isUpdate: false,
          onShowSnack: onShowSnack,
        );
      },
    );
  }

  static Future<void> confirmDeleteItem(
    BuildContext context, {
    required String title,
    required String itemTitle,
    required VoidCallback onConfirmed,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete $title?',
            style: TextStyle(color: kPortfolioTextPrimary, fontWeight: FontWeight.w700)),
        content: Text(
          'Are you sure you want to delete "$itemTitle"?\nThis cannot be undone.',
          style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: kPortfolioTextSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) onConfirmed();
  }
}
