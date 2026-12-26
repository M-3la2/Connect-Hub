import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/portfolio_view_data.dart';
import '../theme/web_portfolio_theme_preset.dart';

/// Developer Terminal / Command-Line HUD portfolio layout.
class TerminalPortfolioView extends StatelessWidget {
  final PortfolioViewData data;
  final WebPortfolioPalette palette;
  final VoidCallback onOpenHireMe;
  final VoidCallback onDownloadAtsPdf;
  final ValueChanged<String> onTrackProjectClick;
  final ValueChanged<String> onTrackSocialClick;

  const TerminalPortfolioView({
    super.key,
    required this.data,
    required this.palette,
    required this.onOpenHireMe,
    required this.onDownloadAtsPdf,
    required this.onTrackProjectClick,
    required this.onTrackSocialClick,
  });

  TextStyle _mono({
    double size = 13.5,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      color: color ?? palette.textPrimary,
      height: height,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final user = data.user;
    final handle = (user.username ?? user.name)
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_-]'), '');

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Container(
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: p.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 32,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── macOS Terminal Chrome ────────────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: p.background,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    border: Border(bottom: BorderSide(color: p.border)),
                  ),
                  child: Row(
                    children: [
                      _dot(const Color(0xFFFF5F56)),
                      const SizedBox(width: 8),
                      _dot(const Color(0xFFFFBD2E)),
                      const SizedBox(width: 8),
                      _dot(const Color(0xFF27C93F)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          '$handle@connecthub: ~/portfolio',
                          overflow: TextOverflow.ellipsis,
                          style: _mono(size: 12, color: p.textSecondary),
                        ),
                      ),
                      TextButton(
                        onPressed: onDownloadAtsPdf,
                        child: Text('[./export-pdf]', style: _mono(size: 12, color: p.textSecondary)),
                      ),
                      const SizedBox(width: 6),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.accent,
                          foregroundColor: const Color(0xFF090909),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: onOpenHireMe,
                        child: Text(
                          './hire-me',
                          style: _mono(size: 12, weight: FontWeight.w700, color: const Color(0xFF090909)),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── whoami ─────────────────────────────────────────────
                      _prompt(handle, 'whoami'),
                      const SizedBox(height: 10),
                      Text(
                        user.name,
                        style: _mono(size: 26, weight: FontWeight.w700, color: p.accent),
                      ),
                      if (user.headline != null && user.headline!.trim().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(user.headline!, style: _mono(size: 14.5, color: p.textPrimary)),
                      ],
                      if ((user.about ?? user.bio)?.trim().isNotEmpty == true) ...[
                        const SizedBox(height: 10),
                        Text(
                          (user.about ?? user.bio)!.trim(),
                          style: _mono(size: 13, color: p.textSecondary, height: 1.65),
                        ),
                      ],
                      if (user.socialLinks.activeLinks.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: user.socialLinks.activeLinks.map((link) {
                            return InkWell(
                              onTap: () {
                                onTrackSocialClick(link.title);
                                launchUrl(Uri.parse(link.url), mode: LaunchMode.externalApplication);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  border: Border.all(color: p.border),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '--${link.key}',
                                  style: _mono(size: 12, color: p.accent),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],

                      // ── skills.json ────────────────────────────────────────
                      if (data.skills.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        _prompt(handle, 'cat skills.json'),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: p.border),
                          ),
                          child: Text(
                            '[\n  ${data.skills.map((s) => '"${s.name}"').join(', ')}\n]',
                            style: _mono(size: 12.5, color: p.accent, height: 1.6),
                          ),
                        ),
                      ],

                      // ── ls -la projects/ ───────────────────────────────────
                      if (data.projects.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        _prompt(handle, 'ls -la projects/'),
                        const SizedBox(height: 12),
                        ...data.projects.map((project) {
                          final url = project.projectUrl?.trim().isNotEmpty == true
                              ? project.projectUrl!.trim()
                              : project.githubUrl?.trim();
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: p.background,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: p.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text('drwxr-xr-x  ', style: _mono(size: 11.5, color: p.textMuted)),
                                    Expanded(
                                      child: Text(
                                        project.title,
                                        style: _mono(size: 14, weight: FontWeight.w700, color: p.accent),
                                      ),
                                    ),
                                    if (url != null && url.isNotEmpty)
                                      TextButton(
                                        onPressed: () {
                                          onTrackProjectClick(project.title);
                                          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                        },
                                        child: Text('open ->', style: _mono(size: 12, color: p.accent)),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  project.description,
                                  style: _mono(size: 12.5, color: p.textSecondary, height: 1.55),
                                ),
                                if (project.technologies.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'stack: ${project.technologies.join(' | ')}',
                                    style: _mono(size: 11.5, color: p.textMuted),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }),
                      ],

                      // ── history --work ─────────────────────────────────────
                      if (data.experiences.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _prompt(handle, 'history --work'),
                        const SizedBox(height: 12),
                        ...data.experiences.map((exp) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '• ${exp.role} @ ${exp.company}',
                                    style: _mono(size: 13.5, weight: FontWeight.w700, color: p.textPrimary),
                                  ),
                                  if (exp.description.trim().isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      '  ${exp.description}',
                                      style: _mono(size: 12.5, color: p.textSecondary, height: 1.5),
                                    ),
                                  ],
                                ],
                              ),
                            )),
                      ],

                      const SizedBox(height: 24),
                      _prompt(handle, 'echo "Ready to collaborate" _'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _prompt(String handle, String command) {
    return Row(
      children: [
        Text('$handle@connecthub', style: _mono(size: 13, weight: FontWeight.w700, color: palette.accent)),
        Text(':~\$ ', style: _mono(size: 13, color: palette.textMuted)),
        Expanded(
          child: Text(command, style: _mono(size: 13, color: palette.textPrimary)),
        ),
      ],
    );
  }
}
