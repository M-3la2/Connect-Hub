import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/portfolio_view_data.dart';
import '../theme/web_portfolio_theme_preset.dart';
import '../widgets/hero_profile_avatar.dart';
import '../widgets/newsletter_and_heatmap_section.dart';

/// Modular Bento-box grid portfolio layout inspired by Bento.me & Read.cv.
class BentoPortfolioView extends StatelessWidget {
  final PortfolioViewData data;
  final WebPortfolioPalette palette;
  final VoidCallback onToggleDark;
  final VoidCallback onOpenHireMe;
  final VoidCallback onDownloadAtsPdf;
  final ValueChanged<String> onTrackProjectClick;
  final ValueChanged<String> onTrackSocialClick;

  const BentoPortfolioView({
    super.key,
    required this.data,
    required this.palette,
    required this.onToggleDark,
    required this.onOpenHireMe,
    required this.onDownloadAtsPdf,
    required this.onTrackProjectClick,
    required this.onTrackSocialClick,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final user = data.user;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Top Bar ───────────────────────────────────────────────────
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: p.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: p.accent.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${user.availabilityStatus ?? 'Open to Opportunities'}${user.timezoneLabel != null && user.timezoneLabel!.trim().isNotEmpty ? ' • ${user.timezoneLabel!.trim()}' : ''}',
                          style: TextStyle(
                            color: p.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (user.pitchVideoUrl != null && user.pitchVideoUrl!.trim().isNotEmpty) ...[
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.accent,
                        side: BorderSide(color: p.accent.withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        onTrackSocialClick('60s Pitch Video');
                        launchUrl(
                          Uri.parse(user.pitchVideoUrl!.trim()),
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      icon: const Icon(Icons.play_circle_fill_rounded, size: 16),
                      label: const Text('60s Pitch'),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (user.sponsorUrl != null && user.sponsorUrl!.trim().isNotEmpty) ...[
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEC4899),
                        side: BorderSide(color: const Color(0xFFEC4899).withValues(alpha: 0.5)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        onTrackSocialClick('Sponsor');
                        launchUrl(
                          Uri.parse(user.sponsorUrl!.trim()),
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      icon: const Icon(Icons.favorite_rounded, size: 15),
                      label: const Text('Sponsor'),
                    ),
                    const SizedBox(width: 8),
                  ],
                  IconButton(
                    tooltip: 'Toggle Light / Dark',
                    onPressed: onToggleDark,
                    icon: Icon(
                      p.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                      color: p.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.textPrimary,
                      side: BorderSide(color: p.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: onDownloadAtsPdf,
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 16),
                    label: const Text('ATS PDF'),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: p.accent,
                      foregroundColor: p.isDark ? const Color(0xFF090909) : Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    onPressed: onOpenHireMe,
                    icon: const Icon(Icons.bolt_rounded, size: 17),
                    label: const Text('Hire Me', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // ── Row 1: Identity Bento Card + Stats/Social Bento Card ──────
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 820;
                  final heroTile = _bentoCard(
                    p,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        HeroProfileAvatar(
                          imageUrl: user.profileImage,
                          name: user.name,
                          size: wide ? 88 : 68,
                          isDark: p.isDark,
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                style: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: wide ? 28 : 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.6,
                                ),
                              ),
                              if (user.headline != null && user.headline!.trim().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  user.headline!,
                                  style: TextStyle(
                                    color: p.accent,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              if (user.location != null && user.location!.trim().isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Icon(Icons.location_on_outlined, size: 14, color: p.textMuted),
                                    const SizedBox(width: 4),
                                    Text(
                                      user.location!,
                                      style: TextStyle(color: p.textMuted, fontSize: 12.5),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );

                  final statsTile = _bentoCard(
                    p,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SNAPSHOT',
                          style: TextStyle(
                            color: p.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 18,
                          runSpacing: 10,
                          children: [
                            _metric(p, '${data.projects.length}', 'Projects'),
                            _metric(p, '${data.experiences.length}', 'Roles'),
                            _metric(p, '${data.skills.length}', 'Skills'),
                            _metric(p, '${data.certificates.length}', 'Certs'),
                          ],
                        ),
                        if (user.socialLinks.activeLinks.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: user.socialLinks.activeLinks.take(5).map((link) {
                              return ActionChip(
                                label: Text(link.title),
                                backgroundColor: p.background,
                                side: BorderSide(color: p.border),
                                labelStyle: TextStyle(
                                  color: p.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                                onPressed: () {
                                  onTrackSocialClick(link.title);
                                  launchUrl(Uri.parse(link.url), mode: LaunchMode.externalApplication);
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  );

                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: heroTile),
                        const SizedBox(width: 16),
                        Expanded(flex: 4, child: statsTile),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [heroTile, const SizedBox(height: 16), statsTile],
                  );
                },
              ),

              const SizedBox(height: 16),

              // ── Row 2: About + Skills ─────────────────────────────────────
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 820;
                  final aboutText = (user.about?.trim().isNotEmpty == true)
                      ? user.about!.trim()
                      : (user.bio?.trim().isNotEmpty == true ? user.bio!.trim() : null);

                  final aboutTile = _bentoCard(
                    p,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _tileTitle(p, Icons.person_outline_rounded, 'About'),
                        const SizedBox(height: 10),
                        Text(
                          aboutText ?? 'Building impactful software and digital products.',
                          style: TextStyle(color: p.textSecondary, fontSize: 14, height: 1.6),
                        ),
                      ],
                    ),
                  );

                  final skillsTile = _bentoCard(
                    p,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _tileTitle(p, Icons.auto_awesome_rounded, 'Core Stack'),
                        const SizedBox(height: 12),
                        if (data.skills.isEmpty)
                          Text('No skills added yet.', style: TextStyle(color: p.textMuted, fontSize: 13))
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: data.skills.map((s) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                                decoration: BoxDecoration(
                                  color: p.accent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: p.accent.withValues(alpha: 0.22)),
                                ),
                                child: Text(
                                  s.name,
                                  style: TextStyle(
                                    color: p.textPrimary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  );

                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 5, child: aboutTile),
                        const SizedBox(width: 16),
                        Expanded(flex: 5, child: skillsTile),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [aboutTile, const SizedBox(height: 16), skillsTile],
                  );
                },
              ),

              // ── Row 3: Projects Grid ──────────────────────────────────────
              if (data.projects.isNotEmpty) ...[
                const SizedBox(height: 16),
                _bentoCard(
                  p,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _tileTitle(p, Icons.rocket_launch_outlined, 'Featured Projects'),
                      const SizedBox(height: 14),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = constraints.maxWidth >= 900
                              ? 3
                              : (constraints.maxWidth >= 560 ? 2 : 1);
                          final itemWidth = (constraints.maxWidth - (14 * (cols - 1))) / cols;
                          return Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: data.projects.map((project) {
                              final url = project.projectUrl?.trim().isNotEmpty == true
                                  ? project.projectUrl!.trim()
                                  : project.githubUrl?.trim();
                              return SizedBox(
                                width: itemWidth,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: url == null || url.isEmpty
                                      ? null
                                      : () {
                                          onTrackProjectClick(project.title);
                                          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                        },
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: p.background,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: p.border),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                project.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: p.textPrimary,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            if (url != null && url.isNotEmpty)
                                              Icon(Icons.arrow_outward_rounded, size: 16, color: p.accent),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          project.description,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: p.textSecondary, fontSize: 13, height: 1.5),
                                        ),
                                        if (project.impactMetric != null && project.impactMetric!.trim().isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF10B981).withValues(alpha: 0.12),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              'Impact: ${project.impactMetric!.trim()}',
                                              style: const TextStyle(
                                                color: Color(0xFF10B981),
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                        if (project.demoVideoUrl != null && project.demoVideoUrl!.trim().isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          InkWell(
                                            onTap: () {
                                              onTrackProjectClick('${project.title} (Demo)');
                                              launchUrl(
                                                Uri.parse(project.demoVideoUrl!.trim()),
                                                mode: LaunchMode.externalApplication,
                                              );
                                            },
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.play_circle_outline_rounded, size: 15, color: p.accent),
                                                const SizedBox(width: 5),
                                                Text(
                                                  'Watch Interactive Demo',
                                                  style: TextStyle(
                                                    color: p.accent,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        if (project.technologies.isNotEmpty) ...[
                                          const SizedBox(height: 10),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 6,
                                            children: project.technologies.take(4).map((t) {
                                              return Text(
                                                '#$t',
                                                style: TextStyle(
                                                  color: p.accent,
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],

              // ── Row 4: Experience & Education ─────────────────────────────
              if (data.experiences.isNotEmpty || data.educations.isNotEmpty) ...[
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 820;
                    final expTile = _bentoCard(
                      p,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _tileTitle(p, Icons.work_outline_rounded, 'Experience'),
                          const SizedBox(height: 12),
                          if (data.experiences.isEmpty)
                            Text('No experience entries yet.', style: TextStyle(color: p.textMuted, fontSize: 13))
                          else
                            ...data.experiences.map((exp) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        exp.role,
                                        style: TextStyle(
                                          color: p.textPrimary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        exp.company,
                                        style: TextStyle(color: p.accent, fontSize: 12.5, fontWeight: FontWeight.w600),
                                      ),
                                      if (exp.description.trim().isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          exp.description,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(color: p.textSecondary, fontSize: 12.5, height: 1.45),
                                        ),
                                      ],
                                    ],
                                  ),
                                )),
                        ],
                      ),
                    );

                    final eduTile = _bentoCard(
                      p,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _tileTitle(p, Icons.school_outlined, 'Education & Certs'),
                          const SizedBox(height: 12),
                          ...data.educations.map((edu) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      edu.institution,
                                      style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w700, fontSize: 14),
                                    ),
                                    Text(
                                      edu.degree,
                                      style: TextStyle(color: p.textSecondary, fontSize: 12.5),
                                    ),
                                  ],
                                ),
                              )),
                          ...data.certificates.map((cert) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Icon(Icons.verified_outlined, size: 15, color: p.accent),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '${cert.title} • ${cert.issuingOrganization}',
                                        style: TextStyle(color: p.textSecondary, fontSize: 12.5),
                                      ),
                                    ),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    );

                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: expTile),
                          const SizedBox(width: 16),
                          Expanded(flex: 4, child: eduTile),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [expTile, const SizedBox(height: 16), eduTile],
                    );
                  },
                ),
              ],

              const SizedBox(height: 16),
              NewsletterAndHeatmapSection(
                ownerUid: user.uid,
                ownerName: user.name,
                palette: p,
                projectCount: data.projects.length,
                experienceCount: data.experiences.length,
                skillCount: data.skills.length,
              ),

              const SizedBox(height: 28),
              Center(
                child: Text(
                  'Built with ConnectHub • Bento Portfolio',
                  style: TextStyle(color: p.textMuted, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bentoCard(WebPortfolioPalette p, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.25 : 0.04),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _tileTitle(WebPortfolioPalette p, IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: p.accent),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _metric(WebPortfolioPalette p, String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            color: p.textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(label, style: TextStyle(color: p.textMuted, fontSize: 11.5)),
      ],
    );
  }
}
