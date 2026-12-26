import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/config/portfolio_config.dart';

/// Featured fictional builder card for guest discovery & pre-signup shortlisting.
class FeaturedBuilderCardData {
  final String handle;
  final String name;
  final String role;
  final String location;
  final List<String> skills;
  final String responsivenessBadge;
  final String? launchpadMedal;
  final String availability;

  const FeaturedBuilderCardData({
    required this.handle,
    required this.name,
    required this.role,
    required this.location,
    required this.skills,
    required this.responsivenessBadge,
    this.launchpadMedal,
    required this.availability,
  });
}

/// Pure helper for building shareable GitHub README & HTML portfolio badges.
class PortfolioEmbedBadgeBuilder {
  static String buildMarkdownBadge(String handle) {
    final clean = handle.trim().isEmpty ? 'your-handle' : handle.trim();
    final url = PortfolioConfig.buildUrl(clean);
    return '[![ConnectHub Portfolio](https://img.shields.io/badge/ConnectHub-Verified_Portfolio-D4AF37?style=for-the-badge)]($url)';
  }

  static String buildHtmlSnippet(String handle) {
    final clean = handle.trim().isEmpty ? 'your-handle' : handle.trim();
    final url = PortfolioConfig.buildUrl(clean);
    return '<a href="$url" target="_blank" rel="noopener">View $clean on ConnectHub</a>';
  }
}

/// Flagship ConnectHub Web Landing Page at `/` featuring:
/// - Hero handle-claim input (`peerlist.io` style)
/// - Guest discovery & pre-signup "Saved (N)" shortlist (`contra.com` style)
/// - Live trust & responsiveness signals (`wellfound.com` style)
/// - 1-click Embeddable GitHub README / Website Badge generator
class ConnectHubLandingPage extends StatefulWidget {
  const ConnectHubLandingPage({super.key});

  @override
  State<ConnectHubLandingPage> createState() => _ConnectHubLandingPageState();
}

class _ConnectHubLandingPageState extends State<ConnectHubLandingPage> {
  final _handleCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();
  String _query = '';
  final Set<String> _savedHandles = {};

  static const List<FeaturedBuilderCardData> _featuredBuilders = [
    FeaturedBuilderCardData(
      handle: 'layla-ai',
      name: 'Layla Mansour (Demo)',
      role: 'Staff Flutter & AI Systems Engineer',
      location: 'Cairo · Remote',
      skills: ['Flutter', 'FastAPI', 'Gemini AI', 'Firebase'],
      responsivenessBadge: 'Responds in < 2h',
      launchpadMedal: '#1 of the Week',
      availability: 'Actively Open',
    ),
    FeaturedBuilderCardData(
      handle: 'omar-systems',
      name: 'Omar Farouk (Demo)',
      role: 'Principal Backend & Cloud Architect',
      location: 'Dubai · Hybrid',
      skills: ['Rust', 'TypeScript', 'Postgres', 'Kubernetes'],
      responsivenessBadge: 'Recently Active',
      launchpadMedal: '#3 of the Week',
      availability: 'Advisory & Fractional',
    ),
    FeaturedBuilderCardData(
      handle: 'nadia-design',
      name: 'Nadia Karim (Demo)',
      role: 'Lead Product Designer & Design Systems',
      location: 'London · Remote',
      skills: ['Figma', 'Design Systems', 'Prototyping', 'UX'],
      responsivenessBadge: 'Responds Quickly',
      availability: 'Open to Freelance',
    ),
    FeaturedBuilderCardData(
      handle: 'tariq-ml',
      name: 'Tariq Hassan (Demo)',
      role: 'Senior Applied AI & MLOps Engineer',
      location: 'Berlin · Remote',
      skills: ['Python', 'PyTorch', 'FastAPI', 'LangGraph'],
      responsivenessBadge: 'Responds in < 4h',
      launchpadMedal: '#2 of the Week',
      availability: 'Actively Open',
    ),
  ];

  @override
  void dispose() {
    _handleCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openPortfolioByHandle() {
    final handle = _handleCtrl.text.trim();
    if (handle.isEmpty) {
      Navigator.of(context).pushNamed('/app');
      return;
    }
    Navigator.of(context).pushNamed('/portfolio/$handle');
  }

  void _showSavedShortlistModal() {
    final saved = _featuredBuilders.where((b) => _savedHandles.contains(b.handle)).toList();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF14151C),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Guest Shortlist (${saved.length})',
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            const Text(
              'Bookmark builders before signing in. Sign in to sync shortlists and send inquiries.',
              style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
            ),
            const SizedBox(height: 12),
            if (saved.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('No profiles bookmarked yet.', style: TextStyle(color: Color(0xFF9CA3AF))),
              )
            else
              ...saved.map((b) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(b.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    subtitle: Text(b.role, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
                    trailing: TextButton(
                      onPressed: () {
                        setState(() => _savedHandles.remove(b.handle));
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Remove'),
                    ),
                  )),
            const SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: const Color(0xFF0A0A0F),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushNamed('/app');
              },
              child: const Text('Sign In to Connect', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _featuredBuilders.where((b) {
      if (_query.isEmpty) return true;
      final hay = '${b.name} ${b.role} ${b.location} ${b.skills.join(' ')}'.toLowerCase();
      return hay.contains(_query);
    }).toList();

    final badgeMarkdown = PortfolioEmbedBadgeBuilder.buildMarkdownBadge(_handleCtrl.text);

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Top Navigation Bar ────────────────────────────────────
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.hub, color: Color(0xFFD4AF37), size: 28),
                          SizedBox(width: 10),
                          Text(
                            'ConnectHub',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFF2E313D)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: _showSavedShortlistModal,
                            icon: const Icon(Icons.bookmark_border, size: 17, color: Color(0xFFD4AF37)),
                            label: Text('Saved (${_savedHandles.length})'),
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD4AF37),
                              foregroundColor: const Color(0xFF0A0A0F),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            ),
                            onPressed: () => Navigator.of(context).pushNamed('/app'),
                            icon: const Icon(Icons.launch, size: 17),
                            label: const Text('Launch App / Sign In', style: TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 44),

                  // ── Hero Section & Handle Claim Loop ──────────────────────
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: const Color(0xFF13151C),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: const Color(0xFF262936)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4AF37).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'ONE TRUSTED CAREER IDENTITY · 60+ BUILT-IN TOOLS',
                            style: TextStyle(
                              color: Color(0xFFD4AF37),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Showcase Proof of Work. Get Hired. Grow Your Network.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            height: 1.15,
                            letterSpacing: -0.7,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Unified AI web portfolios, verified skills, 1:1 mentorship, startup jobs, freelance milestones, and creator monetization — all from one handle.',
                          style: TextStyle(color: Color(0xFFA1A7B8), fontSize: 15, height: 1.5),
                        ),
                        const SizedBox(height: 22),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: 340,
                              child: TextField(
                                controller: _handleCtrl,
                                onChanged: (_) => setState(() {}),
                                style: const TextStyle(color: Colors.white, fontSize: 14),
                                decoration: InputDecoration(
                                  prefixText: 'connecthub.app/ ',
                                  prefixStyle: const TextStyle(color: Color(0xFF8B92A5), fontSize: 13),
                                  hintText: 'your-handle',
                                  hintStyle: const TextStyle(color: Color(0xFF6B7280)),
                                  filled: true,
                                  fillColor: const Color(0xFF0B0C10),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(color: Color(0xFF2E313D)),
                                  ),
                                ),
                              ),
                            ),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFD4AF37),
                                foregroundColor: const Color(0xFF0A0A0F),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              onPressed: _openPortfolioByHandle,
                              icon: const Icon(Icons.arrow_forward, size: 18),
                              label: const Text('Claim / Open Handle', style: TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // ── Guest Talent Discovery & Trust Signals ────────────────
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Discover Verified Builders (Demo Showcase)',
                          style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Ask or search skills, roles, or cities (e.g. Flutter, Rust, Figma, Dubai)...',
                      hintStyle: const TextStyle(color: Color(0xFF6B7280)),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF9CA3AF)),
                      filled: true,
                      fillColor: const Color(0xFF13151C),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFF262936)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 14,
                    runSpacing: 14,
                    children: filtered.map((b) {
                      final isSaved = _savedHandles.contains(b.handle);
                      return SizedBox(
                        width: 350,
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: const Color(0xFF13151C),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFF262936)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      b.name,
                                      style: const TextStyle(
                                          color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15.5),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: isSaved ? 'Remove from Saved' : 'Save to Shortlist',
                                    onPressed: () {
                                      setState(() {
                                        if (isSaved) {
                                          _savedHandles.remove(b.handle);
                                        } else {
                                          _savedHandles.add(b.handle);
                                        }
                                      });
                                    },
                                    icon: Icon(
                                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                                      color: isSaved ? const Color(0xFFD4AF37) : const Color(0xFF9CA3AF),
                                    ),
                                  ),
                                ],
                              ),
                              Text(b.role, style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 13)),
                              const SizedBox(height: 4),
                              Text(b.location, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  _pill(b.availability, const Color(0xFF10B981)),
                                  _pill(b.responsivenessBadge, const Color(0xFF38BDF8)),
                                  if (b.launchpadMedal != null)
                                    _pill(
                                      b.launchpadMedal!,
                                      const Color(0xFFF59E0B),
                                      icon: Icons.star,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: b.skills
                                    .map((s) => Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF1C202B),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(s, style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),

                  // ── Embeddable GitHub README Badge Generator ──────────────
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF13151C),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFF262936)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Embed Your ConnectHub Badge on GitHub READMEs',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15.5),
                        ),
                        const SizedBox(height: 6),
                        SelectableText(
                          badgeMarkdown,
                          style: const TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFD4AF37),
                            side: const BorderSide(color: Color(0xFFD4AF37)),
                          ),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: badgeMarkdown));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('GitHub README Markdown badge copied!')),
                            );
                          },
                          icon: const Icon(Icons.content_copy, size: 16),
                          label: const Text('Copy Markdown Badge'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pill(String label, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
