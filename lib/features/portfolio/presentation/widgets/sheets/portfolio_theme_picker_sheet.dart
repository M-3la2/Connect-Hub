import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:connecthub/core/services/portfolio_sync_service.dart';
import 'package:connecthub/core/utils/app_theme.dart';
import 'package:connecthub/features/portfolio/presentation/widgets/portfolio_theme.dart';
import 'package:connecthub/features/profile/data/models/user_model.dart';
import 'package:connecthub/web_portfolio/theme/web_portfolio_theme_preset.dart';

/// Bottom sheet letting the user customize their public Web Portfolio theme
/// and accent color, immediately syncing changes to `public_portfolios`.
Future<void> showPortfolioThemePickerSheet({
  required BuildContext context,
  required UserModel user,
  required Function(String, {required bool isError}) onShowSnack,
}) async {
  PortfolioThemePreset selectedPreset =
      PortfolioThemePreset.fromString(user.portfolioTheme);
  String selectedAccentHex =
      user.accentColorHex ?? selectedPreset.defaultAccentHex;
  bool saving = false;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.glassBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Customize Web Portfolio Theme',
                  style: TextStyle(
                    color: kPortfolioTextPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pick a layout style and accent color for your public website.',
                  style: TextStyle(color: kPortfolioTextSecondary, fontSize: 13),
                ),
                const SizedBox(height: 16),

                // ── 4 Theme Preset Cards ────────────────────────────────────
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.45,
                  children: PortfolioThemePreset.values.map((preset) {
                    final isSelected = preset == selectedPreset;
                    final bg = WebAccentSwatch.parseHex(preset.previewBgHex, Colors.black);
                    final card = WebAccentSwatch.parseHex(preset.previewCardHex, Colors.grey);
                    final accent = WebAccentSwatch.parseHex(preset.defaultAccentHex, kPortfolioAccent);

                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        setModalState(() {
                          selectedPreset = preset;
                          selectedAccentHex = preset.defaultAccentHex;
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected ? accent : AppColors.glassBorder,
                            width: isSelected ? 2.2 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 14,
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Container(
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: card.withValues(alpha: 0.75),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Icon(Icons.check_circle_rounded, size: 16, color: accent),
                              ],
                            ),
                            const Spacer(),
                            Text(
                              preset.label,
                              style: TextStyle(
                                color: preset.defaultDark ? Colors.white : const Color(0xFF141414),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              preset.tagline,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: (preset.defaultDark ? Colors.white : const Color(0xFF141414))
                                    .withValues(alpha: 0.65),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 18),
                Text(
                  'Accent Color',
                  style: TextStyle(
                    color: kPortfolioTextPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: WebAccentSwatch.curated.map((swatch) {
                    final selected =
                        swatch.hex.toLowerCase() == selectedAccentHex.toLowerCase();
                    return GestureDetector(
                      onTap: () => setModalState(() => selectedAccentHex = swatch.hex),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: swatch.color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? Colors.white : Colors.transparent,
                            width: 2.5,
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: swatch.color.withValues(alpha: 0.55),
                                    blurRadius: 10,
                                  ),
                                ]
                              : null,
                        ),
                        child: selected
                            ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
                            : null,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPortfolioAccent,
                      foregroundColor:
                          AppColors.isDark ? const Color(0xFF141210) : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: saving
                        ? null
                        : () async {
                            setModalState(() => saving = true);
                            try {
                              await FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(user.uid)
                                  .set({
                                'portfolioTheme': selectedPreset.id,
                                'accentColorHex': selectedAccentHex,
                              }, SetOptions(merge: true));

                              if (user.websiteGenerated) {
                                await PortfolioSyncService().syncUserPortfolio(user.uid);
                              }

                              if (ctx.mounted) Navigator.pop(ctx);
                              onShowSnack(
                                'Theme updated to ${selectedPreset.label}!',
                                isError: false,
                              );
                            } catch (e) {
                              setModalState(() => saving = false);
                              onShowSnack('Failed to save theme: $e', isError: true);
                            }
                          },
                    icon: saving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.palette_outlined, size: 18),
                    label: Text(
                      saving ? 'Saving & Syncing...' : 'Apply Theme',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
