import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/launchpad/data/models/launchpad_project_model.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';

/// Weekly Project Launchpad screen where builders launch projects,
/// earn upvotes, and win weekly podium badges.
class LaunchpadView extends StatefulWidget {
  final UserModel currentUser;

  const LaunchpadView({super.key, required this.currentUser});

  @override
  State<LaunchpadView> createState() => _LaunchpadViewState();
}

class _LaunchpadViewState extends State<LaunchpadView> {
  final _service = LaunchpadService();
  late final String _weekKey;

  @override
  void initState() {
    super.initState();
    _weekKey = LaunchpadProjectModel.currentWeekKey();
  }

  Future<void> _showLaunchModal() async {
    final titleCtrl = TextEditingController();
    final taglineCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    final tagsCtrl = TextEditingController();
    bool submitting = false;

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
                'Launch a Project ($_weekKey)',
                style: TextStyle(
                  color: kPortfolioTextPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                style: TextStyle(color: kPortfolioTextPrimary),
                decoration: _dec('Project Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: taglineCtrl,
                maxLines: 2,
                style: TextStyle(color: kPortfolioTextPrimary),
                decoration: _dec('One-line pitch (what problem does it solve?)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: urlCtrl,
                style: TextStyle(color: kPortfolioTextPrimary),
                decoration: _dec('Live Demo or GitHub URL (optional)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: tagsCtrl,
                style: TextStyle(color: kPortfolioTextPrimary),
                decoration: _dec('Tags (comma-separated, e.g. Flutter, AI, SaaS)'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPortfolioAccent,
                    foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (titleCtrl.text.trim().isEmpty || taglineCtrl.text.trim().isEmpty) {
                            return;
                          }
                          setModalState(() => submitting = true);
                          final tags = tagsCtrl.text
                              .split(',')
                              .map((t) => t.trim())
                              .where((t) => t.isNotEmpty)
                              .toList();
                          await _service.launchProject(
                            ownerUid: widget.currentUser.uid,
                            ownerName: widget.currentUser.name,
                            ownerAvatar: widget.currentUser.profileImage,
                            title: titleCtrl.text,
                            tagline: taglineCtrl.text,
                            projectUrl: urlCtrl.text,
                            tags: tags,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  icon: const Icon(Icons.rocket_launch_rounded, size: 18),
                  label: Text(
                    submitting ? 'Launching...' : 'Launch to Weekly Board',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: kPortfolioTextMuted, fontSize: 13),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.glassBorder),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid ?? widget.currentUser.uid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Project Launchpad', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            Text(
              'Weekly Spotlight • $_weekKey',
              style: TextStyle(color: kPortfolioTextMuted, fontSize: 11.5),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kPortfolioAccent,
        foregroundColor: AppColors.isDark ? const Color(0xFF141210) : Colors.white,
        onPressed: _showLaunchModal,
        icon: const Icon(Icons.rocket_launch_rounded, size: 18),
        label: const Text('Launch Project', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: StreamBuilder<List<LaunchpadProjectModel>>(
        stream: _service.streamWeeklyLaunches(weekKey: _weekKey),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final launches = snapshot.data ?? const [];
          if (launches.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Text(
                  'No projects launched yet this week.\nBe the first to launch your work on ConnectHub Launchpad!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 14, height: 1.5),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: launches.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = launches[index];
              final rank = index + 1;
              final upvoted = item.hasUpvoted(currentUid);

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: rank <= 3
                        ? kPortfolioAccent.withValues(alpha: 0.45)
                        : AppColors.glassBorder,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Rank badge
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: rank <= 3
                            ? kPortfolioAccent.withValues(alpha: 0.16)
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '#$rank',
                        style: TextStyle(
                          color: rank <= 3 ? kPortfolioAccent : kPortfolioTextSecondary,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: TextStyle(
                              color: kPortfolioTextPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.tagline,
                            style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13, height: 1.4),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'by ${item.ownerName}',
                            style: TextStyle(color: kPortfolioTextMuted, fontSize: 11.5),
                          ),
                          if (item.tags.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: item.tags
                                  .map((t) => Text('#$t', style: TextStyle(color: kPortfolioAccent, fontSize: 11.5)))
                                  .toList(),
                            ),
                          ],
                          if (item.projectUrl != null && item.projectUrl!.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            InkWell(
                              onTap: () => launchUrl(
                                Uri.parse(item.projectUrl!),
                                mode: LaunchMode.externalApplication,
                              ),
                              child: Text(
                                'View Project ->',
                                style: TextStyle(
                                  color: kPortfolioAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Upvote button
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _service.toggleUpvote(
                        launchId: item.id,
                        uid: currentUid,
                        currentlyUpvoted: upvoted,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: upvoted
                              ? kPortfolioAccent.withValues(alpha: 0.18)
                              : AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: upvoted ? kPortfolioAccent : AppColors.glassBorder,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.keyboard_arrow_up_rounded,
                              color: upvoted ? kPortfolioAccent : kPortfolioTextSecondary,
                              size: 20,
                            ),
                            Text(
                              '${item.upvotesCount}',
                              style: TextStyle(
                                color: upvoted ? kPortfolioAccent : kPortfolioTextPrimary,
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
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
