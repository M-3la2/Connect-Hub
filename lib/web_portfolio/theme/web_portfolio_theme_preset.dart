import 'package:flutter/material.dart';
import 'web_colors.dart';

/// Supported public web portfolio layout & visual themes.
enum PortfolioThemePreset {
  titanium(
    id: 'titanium',
    label: 'Warm Titanium',
    tagline: 'Editorial beige & bronze luxury canvas',
    defaultDark: false,
    defaultAccentHex: '#88735C',
    previewBgHex: '#F3EFE9',
    previewCardHex: '#FFFFFF',
  ),
  luxuryDark(
    id: 'luxury_dark',
    label: 'Obsidian Gold',
    tagline: 'Deep obsidian black with champagne gold',
    defaultDark: true,
    defaultAccentHex: '#D4AF37',
    previewBgHex: '#090909',
    previewCardHex: '#171717',
  ),
  bentoGrid(
    id: 'bento_grid',
    label: 'Bento Grid',
    tagline: 'Modular interactive cards inspired by Bento.me',
    defaultDark: false,
    defaultAccentHex: '#6366F1',
    previewBgHex: '#F5F6FA',
    previewCardHex: '#FFFFFF',
  ),
  terminal(
    id: 'terminal',
    label: 'Dev Terminal',
    tagline: 'Monospace command-line HUD for builders',
    defaultDark: true,
    defaultAccentHex: '#10B981',
    previewBgHex: '#0D1117',
    previewCardHex: '#161B22',
  );

  final String id;
  final String label;
  final String tagline;
  final bool defaultDark;
  final String defaultAccentHex;
  final String previewBgHex;
  final String previewCardHex;

  const PortfolioThemePreset({
    required this.id,
    required this.label,
    required this.tagline,
    required this.defaultDark,
    required this.defaultAccentHex,
    required this.previewBgHex,
    required this.previewCardHex,
  });

  static PortfolioThemePreset fromString(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final preset in PortfolioThemePreset.values) {
      if (preset.id == normalized) return preset;
    }
    return PortfolioThemePreset.titanium;
  }
}

/// Curated accent color swatch for portfolio customization.
class WebAccentSwatch {
  final String name;
  final String hex;
  final Color color;

  const WebAccentSwatch({
    required this.name,
    required this.hex,
    required this.color,
  });

  static const List<WebAccentSwatch> curated = [
    WebAccentSwatch(name: 'Bronze', hex: '#88735C', color: Color(0xFF88735C)),
    WebAccentSwatch(name: 'Gold', hex: '#D4AF37', color: Color(0xFFD4AF37)),
    WebAccentSwatch(name: 'Emerald', hex: '#10B981', color: Color(0xFF10B981)),
    WebAccentSwatch(name: 'Indigo', hex: '#6366F1', color: Color(0xFF6366F1)),
    WebAccentSwatch(name: 'Sky', hex: '#0EA5E9', color: Color(0xFF0EA5E9)),
    WebAccentSwatch(name: 'Rose', hex: '#EC4899', color: Color(0xFFEC4899)),
  ];

  static Color parseHex(String? hex, Color fallback) {
    if (hex == null || hex.trim().isEmpty) return fallback;
    final clean = hex.trim().replaceFirst('#', '');
    if (clean.length != 6 && clean.length != 8) return fallback;
    final value = int.tryParse(clean.length == 6 ? 'FF$clean' : clean, radix: 16);
    if (value == null) return fallback;
    return Color(value);
  }
}

/// Resolved runtime color palette for a chosen [PortfolioThemePreset].
class WebPortfolioPalette {
  final PortfolioThemePreset preset;
  final bool isDark;
  final Color background;
  final Color surface;
  final Color card;
  final Color border;
  final Color accent;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  const WebPortfolioPalette({
    required this.preset,
    required this.isDark,
    required this.background,
    required this.surface,
    required this.card,
    required this.border,
    required this.accent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  factory WebPortfolioPalette.resolve({
    required PortfolioThemePreset preset,
    String? accentColorHex,
    bool? isDarkOverride,
  }) {
    final isDark = isDarkOverride ?? preset.defaultDark;
    final defaultAccent = WebAccentSwatch.parseHex(
      preset.defaultAccentHex,
      isDark ? WebColors.darkPrimary : WebColors.lightPrimary,
    );
    final accent = WebAccentSwatch.parseHex(accentColorHex, defaultAccent);

    switch (preset) {
      case PortfolioThemePreset.luxuryDark:
        if (isDark) {
          return WebPortfolioPalette(
            preset: preset,
            isDark: true,
            background: const Color(0xFF090909),
            surface: const Color(0xFF141414),
            card: const Color(0xFF1B1B1B),
            border: accent.withValues(alpha: 0.24),
            accent: accent,
            textPrimary: const Color(0xFFF8F8F8),
            textSecondary: const Color(0xFFB8B8B8),
            textMuted: const Color(0xFF7D7D7D),
          );
        }
        return WebPortfolioPalette(
          preset: preset,
          isDark: false,
          background: const Color(0xFFFAF8F5),
          surface: const Color(0xFFFFFFFF),
          card: const Color(0xFFFDFBF7),
          border: accent.withValues(alpha: 0.25),
          accent: accent,
          textPrimary: const Color(0xFF141414),
          textSecondary: const Color(0xFF525252),
          textMuted: const Color(0xFF8A8A8A),
        );

      case PortfolioThemePreset.bentoGrid:
        if (isDark) {
          return WebPortfolioPalette(
            preset: preset,
            isDark: true,
            background: const Color(0xFF0F1117),
            surface: const Color(0xFF171A23),
            card: const Color(0xFF1D212D),
            border: const Color(0xFF2B3142),
            accent: accent,
            textPrimary: const Color(0xFFF8FAFC),
            textSecondary: const Color(0xFF94A3B8),
            textMuted: const Color(0xFF64748B),
          );
        }
        return WebPortfolioPalette(
          preset: preset,
          isDark: false,
          background: const Color(0xFFF4F6FB),
          surface: const Color(0xFFFFFFFF),
          card: const Color(0xFFFFFFFF),
          border: const Color(0xFFE2E8F0),
          accent: accent,
          textPrimary: const Color(0xFF0F172A),
          textSecondary: const Color(0xFF475569),
          textMuted: const Color(0xFF94A3B8),
        );

      case PortfolioThemePreset.terminal:
        return WebPortfolioPalette(
          preset: preset,
          isDark: true,
          background: const Color(0xFF0D1117),
          surface: const Color(0xFF161B22),
          card: const Color(0xFF161B22),
          border: const Color(0xFF30363D),
          accent: accent,
          textPrimary: const Color(0xFFE6EDF3),
          textSecondary: const Color(0xFF8B949E),
          textMuted: const Color(0xFF6E7681),
        );

      case PortfolioThemePreset.titanium:
        return WebPortfolioPalette(
          preset: preset,
          isDark: isDark,
          background: WebColors.getBackground(isDark: isDark),
          surface: WebColors.getSurface(isDark: isDark),
          card: WebColors.getSurfaceCard(isDark: isDark),
          border: WebColors.getBorder(isDark: isDark),
          accent: accent,
          textPrimary: WebColors.getTextPrimary(isDark: isDark),
          textSecondary: WebColors.getTextSecondary(isDark: isDark),
          textMuted: WebColors.getTextMuted(isDark: isDark),
        );
    }
  }
}
