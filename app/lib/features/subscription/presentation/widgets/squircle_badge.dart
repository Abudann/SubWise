import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';

/// Botanical pastel visual metadata for recognized subscription presets.
class _BrandVisual {
  const _BrandVisual({
    required this.monogram,
    required this.lightBg,
    required this.lightFg,
    required this.darkBg,
    required this.darkFg,
  });

  final String monogram;
  final Color lightBg;
  final Color lightFg;
  final Color darkBg;
  final Color darkFg;
}

/// A soft botanical squircle badge displaying, in priority order:
/// 1. User-uploaded custom category image icon ([customIconPath])
/// 2. Warm pastel botanical monogram badge for recognized presets
/// 3. Simple color-matched [LucideIcons] category icon
class SquircleBadge extends StatelessWidget {
  /// Creates a [SquircleBadge].
  const SquircleBadge({
    this.brandKey,
    this.monogram,
    this.categoryIcon,
    this.categoryColor,
    this.customIconPath,
    this.size = 42,
    this.isCircular = false,
    super.key,
  });

  /// Optional brand identifier (e.g. `'netflix'`, `'spotify'`).
  final String? brandKey;

  /// Optional explicit 2-letter monogram override.
  final String? monogram;

  /// Optional category icon key used when no custom image/brand is active.
  final String? categoryIcon;

  /// Optional category color ([Color], ARGB [int], or hex [String]).
  final Object? categoryColor;

  /// Optional local file path for a user-uploaded category icon image.
  final String? customIconPath;

  /// Width and height of the badge in logical pixels. Defaults to 42.
  final double size;

  /// Whether to render as an expressive full circle instead of a squircle.
  final bool isCircular;

  static const _BrandVisual _roseBrand = _BrandVisual(
    monogram: 'NF',
    lightBg: Color(0xFFF5E4E7),
    lightFg: Color(0xFF9B4253),
    darkBg: Color(0xFF322026),
    darkFg: Color(0xFFE092A1),
  );
  static const _BrandVisual _tealBrand = _BrandVisual(
    monogram: 'SP',
    lightBg: Color(0xFFDFEFE8),
    lightFg: Color(0xFF2A6856),
    darkBg: Color(0xFF182D26),
    darkFg: Color(0xFF7CC2AC),
  );
  static const _BrandVisual _skyBrand = _BrandVisual(
    monogram: 'GH',
    lightBg: Color(0xFFDFEEF2),
    lightFg: Color(0xFF2B6270),
    darkBg: Color(0xFF1B3137),
    darkFg: Color(0xFF8AC5D4),
  );
  static const _BrandVisual _steelBrand = _BrandVisual(
    monogram: 'FG',
    lightBg: Color(0xFFE3EAF2),
    lightFg: Color(0xFF395578),
    darkBg: Color(0xFF1C2736),
    darkFg: Color(0xFF8FB0D6),
  );
  static const _BrandVisual _coralBrand = _BrandVisual(
    monogram: 'IH',
    lightBg: Color(0xFFFDEEE8),
    lightFg: Color(0xFFB04324),
    darkBg: Color(0xFF3A211A),
    darkFg: Color(0xFFF28C6B),
  );
  static const _BrandVisual _plumBrand = _BrandVisual(
    monogram: 'XB',
    lightBg: Color(0xFFECE6F2),
    lightFg: Color(0xFF5F4B78),
    darkBg: Color(0xFF261E31),
    darkFg: Color(0xFFB19CCB),
  );
  static const _BrandVisual _amberBrand = _BrandVisual(
    monogram: 'PL',
    lightBg: Color(0xFFF7ECD3),
    lightFg: Color(0xFF96651A),
    darkBg: Color(0xFF332814),
    darkFg: Color(0xFFE4B865),
  );

  static const Map<String, _BrandVisual> _brandVisuals = <String, _BrandVisual>{
    'netflix': _roseBrand,
    'spotify': _tealBrand,
    'youtube': _BrandVisual(
      monogram: 'YT',
      lightBg: Color(0xFFF5E4E7),
      lightFg: Color(0xFF9B4253),
      darkBg: Color(0xFF322026),
      darkFg: Color(0xFFE092A1),
    ),
    'youtube_premium': _BrandVisual(
      monogram: 'YT',
      lightBg: Color(0xFFF5E4E7),
      lightFg: Color(0xFF9B4253),
      darkBg: Color(0xFF322026),
      darkFg: Color(0xFFE092A1),
    ),
    'indihome': _coralBrand,
    'pln': _amberBrand,
    'bpjs': _BrandVisual(
      monogram: 'BP',
      lightBg: Color(0xFFDFEFE8),
      lightFg: Color(0xFF2A6856),
      darkBg: Color(0xFF182D26),
      darkFg: Color(0xFF7CC2AC),
    ),
    'bpjs_kesehatan': _BrandVisual(
      monogram: 'BP',
      lightBg: Color(0xFFDFEFE8),
      lightFg: Color(0xFF2A6856),
      darkBg: Color(0xFF182D26),
      darkFg: Color(0xFF7CC2AC),
    ),
    'github': _skyBrand,
    'github_pro': _skyBrand,
    'chatgpt': _BrandVisual(
      monogram: 'AI',
      lightBg: Color(0xFFDFEFE8),
      lightFg: Color(0xFF2A6856),
      darkBg: Color(0xFF182D26),
      darkFg: Color(0xFF7CC2AC),
    ),
    'chatgpt_plus': _BrandVisual(
      monogram: 'AI',
      lightBg: Color(0xFFDFEFE8),
      lightFg: Color(0xFF2A6856),
      darkBg: Color(0xFF182D26),
      darkFg: Color(0xFF7CC2AC),
    ),
    'openai': _BrandVisual(
      monogram: 'AI',
      lightBg: Color(0xFFDFEFE8),
      lightFg: Color(0xFF2A6856),
      darkBg: Color(0xFF182D26),
      darkFg: Color(0xFF7CC2AC),
    ),
    'figma': _steelBrand,
    'figma_pro': _steelBrand,
    'figma_professional': _steelBrand,
    'icloud': _BrandVisual(
      monogram: 'IC',
      lightBg: Color(0xFFDFEEF2),
      lightFg: Color(0xFF2B6270),
      darkBg: Color(0xFF1B3137),
      darkFg: Color(0xFF8AC5D4),
    ),
    'apple': _BrandVisual(
      monogram: 'AP',
      lightBg: Color(0xFFEAE2D2),
      lightFg: Color(0xFF57544A),
      darkBg: Color(0xFF262A25),
      darkFg: Color(0xFFA7A295),
    ),
    'disney': _BrandVisual(
      monogram: 'DP',
      lightBg: Color(0xFFE3EAF2),
      lightFg: Color(0xFF395578),
      darkBg: Color(0xFF1C2736),
      darkFg: Color(0xFF8FB0D6),
    ),
    'vidio': _BrandVisual(
      monogram: 'VD',
      lightBg: Color(0xFFF5E4E7),
      lightFg: Color(0xFF9B4253),
      darkBg: Color(0xFF322026),
      darkFg: Color(0xFFE092A1),
    ),
    'adobe': _BrandVisual(
      monogram: 'AD',
      lightBg: Color(0xFFFDEEE8),
      lightFg: Color(0xFFB04324),
      darkBg: Color(0xFF3A211A),
      darkFg: Color(0xFFF28C6B),
    ),
    'notion': _BrandVisual(
      monogram: 'NT',
      lightBg: Color(0xFFEAE2D2),
      lightFg: Color(0xFF57544A),
      darkBg: Color(0xFF262A25),
      darkFg: Color(0xFFA7A295),
    ),
    'canva': _BrandVisual(
      monogram: 'CV',
      lightBg: Color(0xFFDFEEF2),
      lightFg: Color(0xFF2B6270),
      darkBg: Color(0xFF1B3137),
      darkFg: Color(0xFF8AC5D4),
    ),
    'google_one': _BrandVisual(
      monogram: 'G1',
      lightBg: Color(0xFFDFEEF2),
      lightFg: Color(0xFF2B6270),
      darkBg: Color(0xFF1B3137),
      darkFg: Color(0xFF8AC5D4),
    ),
    'telkomsel': _BrandVisual(
      monogram: 'TS',
      lightBg: Color(0xFFFDEEE8),
      lightFg: Color(0xFFB04324),
      darkBg: Color(0xFF3A211A),
      darkFg: Color(0xFFF28C6B),
    ),
    'biznet': _BrandVisual(
      monogram: 'BZ',
      lightBg: Color(0xFFE3EAF2),
      lightFg: Color(0xFF395578),
      darkBg: Color(0xFF1C2736),
      darkFg: Color(0xFF8FB0D6),
    ),
    'xbox': _plumBrand,
  };

  /// Resolves a dynamic color representation ([Color], ARGB [int], or hex
  /// [String]) into a [Color], returning [fallback] if invalid or null.
  static Color resolveColor(Object? colorValue, Color fallback) {
    if (colorValue is Color) {
      return colorValue;
    }
    if (colorValue is int) {
      return Color(colorValue);
    }
    if (colorValue is String && colorValue.trim().isNotEmpty) {
      final cleaned = colorValue.trim().replaceFirst('#', '');
      final hex = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
      final parsed = int.tryParse(hex, radix: 16);
      if (parsed != null) {
        return Color(parsed);
      }
    }
    return fallback;
  }

  /// Derives a soft botanical pastel background tint for [accent] appropriate
  /// for the current [brightness].
  static Color softTintFor(Color accent, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    if (isDark) {
      return Color.lerp(const Color(0xFF192920), accent, 0.24) ??
          const Color(0xFF21352A);
    }
    return Color.lerp(const Color(0xFFFDFBF7), accent, 0.14) ??
        const Color(0xFFEAE2D2);
  }

  /// Derives a readable foreground hue for [accent] on its soft tint.
  static Color readableForegroundFor(Color accent, Brightness brightness) {
    if (brightness == Brightness.dark) {
      return Color.lerp(accent, const Color(0xFFF5F0E6), 0.42) ?? accent;
    }
    return Color.lerp(accent, const Color(0xFF1A261E), 0.12) ?? accent;
  }

  /// Resolves a category icon string key into a crisp simple
  /// [LucideIcons] glyph. Defaults to [LucideIcons.layoutGrid] ("Lainnya").
  static IconData resolveCategoryIcon(String? iconKey) {
    final normalized = iconKey?.trim().toLowerCase() ?? '';
    return switch (normalized) {
      'play_circle' ||
      'movie' ||
      'tv' ||
      'entertainment' ||
      'hiburan' ||
      'streaming' =>
        LucideIcons.play,
      'music_note' || 'music' || 'audio' => LucideIcons.music,
      'bolt' || 'electric_bolt' || 'utilities' || 'utilitas' => LucideIcons.zap,
      'wifi' || 'internet' => LucideIcons.wifi,
      'favorite' ||
      'health_and_safety' ||
      'health' ||
      'kesehatan' ||
      'medical_services' =>
        LucideIcons.heart,
      'work' || 'productivity' || 'produktivitas' => LucideIcons.briefcase,
      'code' || 'developer_mode' || 'dev' => LucideIcons.terminal,
      'design_services' || 'design' || 'palette' => LucideIcons.penTool,
      'cloud' || 'storage' || 'cloud & hosting' => LucideIcons.cloud,
      'school' || 'education' || 'pendidikan' => LucideIcons.graduationCap,
      'sports_esports' || 'gaming' || 'games' => LucideIcons.gamepad2,
      'fitness_center' || 'fitness' || 'olahraga' => LucideIcons.dumbbell,
      'shopping_bag' || 'shopping' || 'belanja' => LucideIcons.shoppingBag,
      'newspaper' || 'news' || 'berita' => LucideIcons.newspaper,
      'directions_car' || 'transport' || 'transportasi' => LucideIcons.car,
      'home' || 'housing' || 'rumah' || 'rumah tangga' => LucideIcons.house,
      'account_balance' || 'finance' || 'keuangan' => LucideIcons.landmark,
      'more_horiz' || 'other' || 'lainnya' => LucideIcons.layoutGrid,
      _ => LucideIcons.layoutGrid,
    };
  }

  String? _resolveMonogram(_BrandVisual? brandVisual) {
    final explicit = monogram?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      return _toTwoCharMonogram(explicit);
    }
    if (brandVisual != null) {
      return brandVisual.monogram;
    }
    final key = brandKey?.trim();
    if (key != null && key.isNotEmpty) {
      return _toTwoCharMonogram(key.replaceAll(RegExp('[_-]+'), ' '));
    }
    return null;
  }

  String _toTwoCharMonogram(String raw) {
    final words = raw
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) {
      return 'SW';
    }
    if (words.length >= 2) {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
    final single = words.first;
    if (single.length >= 2) {
      return single.substring(0, 2).toUpperCase();
    }
    return single.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final colors = theme.extension<SubWiseColors>()!;
    final cornerRadius = isCircular ? size / 2 : size * 0.32;
    final radius = BorderRadius.circular(cornerRadius);

    final fallbackBadge = _buildMonogramOrCategoryBadge(
      colors: colors,
      brightness: brightness,
      radius: radius,
    );

    final iconPath = customIconPath?.trim();
    if (iconPath != null && iconPath.isNotEmpty) {
      final file = File(iconPath);
      if (file.existsSync()) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: radius,
            border: Border.all(
              color: colors.border.withValues(alpha: 0.75),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              (cornerRadius - 1).clamp(4.0, cornerRadius),
            ),
            child: Image.file(
              file,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallbackBadge,
            ),
          ),
        );
      }
    }

    return fallbackBadge;
  }

  Widget _buildMonogramOrCategoryBadge({
    required SubWiseColors colors,
    required Brightness brightness,
    required BorderRadius radius,
  }) {
    final isDark = brightness == Brightness.dark;
    final normalizedKey = brandKey?.trim().toLowerCase();
    final brandVisual =
        normalizedKey != null ? _brandVisuals[normalizedKey] : null;
    final resolvedMonogram = _resolveMonogram(brandVisual);

    if (brandVisual != null && resolvedMonogram != null) {
      final bg = isDark ? brandVisual.darkBg : brandVisual.lightBg;
      final fg = isDark ? brandVisual.darkFg : brandVisual.lightFg;

      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: radius,
        ),
        alignment: Alignment.center,
        child: Text(
          resolvedMonogram,
          maxLines: 1,
          style: AppTypography.cardTitle.copyWith(
            fontWeight: FontWeight.w800,
            color: fg,
            letterSpacing: 0.2,
            fontSize: size < 36 ? 11 : 13.5,
          ),
        ),
      );
    }

    final accentColor = resolveColor(categoryColor, colors.primary);
    final surfaceColor = softTintFor(accentColor, brightness);
    final foregroundColor = readableForegroundFor(accentColor, brightness);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: radius,
      ),
      alignment: Alignment.center,
      child: resolvedMonogram != null
          ? Text(
              resolvedMonogram,
              maxLines: 1,
              style: AppTypography.cardTitle.copyWith(
                fontWeight: FontWeight.w800,
                color: foregroundColor,
                letterSpacing: 0.2,
                fontSize: size < 36 ? 11 : 13.5,
              ),
            )
          : Icon(
              resolveCategoryIcon(categoryIcon),
              size: size * 0.46,
              color: foregroundColor,
            ),
    );
  }
}
