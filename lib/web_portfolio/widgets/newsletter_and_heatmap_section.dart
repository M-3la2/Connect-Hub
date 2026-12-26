import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../theme/web_portfolio_theme_preset.dart';

/// Deterministic 12-week Builder Activity Heatmap helper (GitHub/WakaTime-style).
class BuilderHeatmapHelper {
  static List<int> generate12WeekActivity({
    required int projectCount,
    required int experienceCount,
    required int skillCount,
    required int seedOffset,
  }) {
    final totalCells = 12 * 7; // 84 days
    final baseWeight = (projectCount * 2 + experienceCount + skillCount).clamp(1, 20);
    return List<int>.generate(totalCells, (i) {
      final hash = ((i * 37 + seedOffset * 13 + baseWeight * 7) % 11);
      if (hash <= 2) return 0;
      if (hash <= 5) return 1;
      if (hash <= 7) return 2;
      if (hash <= 9) return 3;
      return 4;
    });
  }

  static bool isValidEmail(String raw) {
    final trimmed = raw.trim();
    return trimmed.length >= 5 &&
        trimmed.length <= 150 &&
        trimmed.contains('@') &&
        trimmed.contains('.') &&
        !trimmed.contains(' ');
  }
}

/// Public Web Portfolio section combining a 12-Week Builder Activity Heatmap
/// and a Substack-style Newsletter Subscribe card backed by Firestore.
class NewsletterAndHeatmapSection extends StatefulWidget {
  final String ownerUid;
  final String ownerName;
  final WebPortfolioPalette palette;
  final int projectCount;
  final int experienceCount;
  final int skillCount;

  const NewsletterAndHeatmapSection({
    super.key,
    required this.ownerUid,
    required this.ownerName,
    required this.palette,
    required this.projectCount,
    required this.experienceCount,
    required this.skillCount,
  });

  @override
  State<NewsletterAndHeatmapSection> createState() => _NewsletterAndHeatmapSectionState();
}

class _NewsletterAndHeatmapSectionState extends State<NewsletterAndHeatmapSection> {
  final _emailCtrl = TextEditingController();
  bool _submitting = false;
  bool _subscribed = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _subscribe() async {
    final email = _emailCtrl.text.trim();
    if (!BuilderHeatmapHelper.isValidEmail(email)) {
      setState(() => _error = 'Please enter a valid email address.');
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.ownerUid)
          .collection('newsletter_subscribers')
          .add({
        'email': email,
        'subscribedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) {
        setState(() {
          _subscribed = true;
          _submitting = false;
        });
        _emailCtrl.clear();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = 'Could not subscribe right now. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final cells = BuilderHeatmapHelper.generate12WeekActivity(
      projectCount: widget.projectCount,
      experienceCount: widget.experienceCount,
      skillCount: widget.skillCount,
      seedOffset: widget.ownerUid.hashCode.abs() % 97,
    );
    final activeDays = cells.where((v) => v > 0).length;

    Color cellColor(int level) {
      switch (level) {
        case 0:
          return p.border.withValues(alpha: 0.55);
        case 1:
          return p.accent.withValues(alpha: 0.25);
        case 2:
          return p.accent.withValues(alpha: 0.50);
        case 3:
          return p.accent.withValues(alpha: 0.78);
        default:
          return p.accent;
      }
    }

    final heatmapCard = Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.grid_view_rounded, size: 18, color: p.accent),
              const SizedBox(width: 8),
              Text(
                'Builder Activity (12 Weeks)',
                style: TextStyle(color: p.textPrimary, fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '$activeDays active days',
                style: TextStyle(color: p.accent, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: cells
                .map((lvl) => Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: cellColor(lvl),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );

    final newsletterCard = Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.mark_email_unread_outlined, size: 18, color: p.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Join ${widget.ownerName}\'s Newsletter',
                  style: TextStyle(color: p.textPrimary, fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Get build-in-public updates, architecture deep dives, and new releases.',
            style: TextStyle(color: p.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          if (_subscribed)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 18),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Subscribed! You are on the list.',
                      style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(color: p.textPrimary, fontSize: 13.5),
                    decoration: InputDecoration(
                      hintText: 'you@company.com',
                      hintStyle: TextStyle(color: p.textMuted),
                      isDense: true,
                      filled: true,
                      fillColor: p.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: p.border),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.accent,
                    foregroundColor: p.isDark ? const Color(0xFF090909) : Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  ),
                  onPressed: _submitting ? null : _subscribe,
                  child: Text(_submitting ? '...' : 'Subscribe',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(_error!, style: const TextStyle(color: Colors.redAccent, fontSize: 12)),
            ],
          ],
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 820) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: heatmapCard),
              const SizedBox(width: 16),
              Expanded(flex: 5, child: newsletterCard),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [heatmapCard, const SizedBox(height: 16), newsletterCard],
        );
      },
    );
  }
}
