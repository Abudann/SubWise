import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/constants/app_colors.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';
import 'package:subwise/features/subscription/presentation/widgets/urgency_pill.dart';
import 'package:subwise/shared/widgets/expressive_shapes.dart';
import 'package:subwise/shared/widgets/subwise_logo.dart';
import 'package:subwise/shared/widgets/wavy_progress_bar.dart';

/// Three-slide Botanical Expressive onboarding introducing SubWise's offline
/// ledger, wavy category allocation, timely reminders, and primary currency.
class OnboardingScreen extends ConsumerStatefulWidget {
  /// Creates an [OnboardingScreen].
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const int _totalSlides = 3;
  static const List<String> _quickCurrenciesEn = <String>[
    'USD',
    'EUR',
    'GBP',
    'SGD',
    'IDR',
  ];
  static const List<String> _quickCurrenciesId = <String>[
    'IDR',
    'USD',
    'SGD',
    'EUR',
  ];

  late final PageController _pageController;
  int _currentPage = 0;
  bool _isCompleting = false;
  bool _userPickedCurrency = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  Future<void> _selectLanguage(String languageCode) async {
    unawaited(HapticFeedback.selectionClick());
    await ref.read(appLanguageProvider.notifier).setLanguage(languageCode);
    if (!_userPickedCurrency) {
      final prefs = ref.read(sharedPreferencesProvider);
      if (prefs.getString(SettingsKeys.primaryCurrency) == null) {
        final suggested = languageCode == 'id' ? 'IDR' : 'USD';
        await ref.read(primaryCurrencyProvider.notifier).setCurrency(suggested);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    if (_isCompleting) {
      return;
    }
    setState(() => _isCompleting = true);

    await completeOnboarding(ref);
    if (!mounted) {
      return;
    }
    context.go('/');
  }

  Future<void> _handlePrimaryAction() async {
    if (_currentPage < _totalSlides - 1) {
      await _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await _finishOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final selectedLanguage = ref.watch(appLanguageProvider);
    final selectedCurrency = ref.watch(primaryCurrencyProvider);
    final isLastSlide = _currentPage == _totalSlides - 1;
    final quickCurrencies = selectedLanguage == 'id'
        ? _quickCurrenciesId
        : _quickCurrenciesEn;

    return Scaffold(
      backgroundColor: colors.canvas,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Row(
                children: <Widget>[
                  const ExcludeSemantics(
                    child: SubWiseLogo(size: 30),
                  ),
                  const SizedBox(width: 9),
                  Flexible(
                    child: Text(
                      'SubWise',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.sectionTitle.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '0${_currentPage + 1} / 0$_totalSlides',
                      style: AppTypography.monoBadge.copyWith(
                        color: colors.textSecondary,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  TextButton(
                    onPressed: _isCompleting ? null : _finishOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.textSecondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                    ),
                    child: Text(
                      l10n.onboardingSkip,
                      style: AppTypography.body.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: <Widget>[
                  _OnboardingSlideLayout(
                    topContent: _LanguageChoiceStrip(
                      selectedLanguage: selectedLanguage,
                      onSelected: (code) => unawaited(_selectLanguage(code)),
                    ),
                    visual: const _PrivateLedgerVisual(),
                    title: l10n.onboardingSlide1Title,
                    body: l10n.onboardingSlide1Body,
                  ),
                  _OnboardingSlideLayout(
                    visual: const _CategoryBreakdownVisual(),
                    title: l10n.onboardingSlide2Title,
                    body: l10n.onboardingSlide2Body,
                  ),
                  _OnboardingSlideLayout(
                    visual: const _TimelyReminderVisual(),
                    title: l10n.onboardingSlide3Title,
                    body: l10n.onboardingSlide3Body,
                    extraContent: _CurrencyChoiceStrip(
                      currencies: quickCurrencies,
                      selectedCurrency: selectedCurrency,
                      onSelected: (code) {
                        _userPickedCurrency = true;
                        unawaited(HapticFeedback.selectionClick());
                        unawaited(
                          ref
                              .read(primaryCurrencyProvider.notifier)
                              .setCurrency(code),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(_totalSlides, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isActive ? 26 : 8,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isActive ? colors.primary : colors.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _isCompleting ? null : _handlePrimaryAction,
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        isLastSlide
                            ? l10n.onboardingStart
                            : l10n.onboardingNext,
                        style: AppTypography.cardTitle.copyWith(
                          color: colors.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageChoiceStrip extends StatelessWidget {
  const _LanguageChoiceStrip({
    required this.selectedLanguage,
    required this.onSelected,
  });

  final String selectedLanguage;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    const options = <(String, String)>[
      ('en', 'English'),
      ('id', 'Bahasa Indonesia'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(
              LucideIcons.globe,
              size: 13,
              color: colors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              l10n.onboardingLanguageLabel,
              style: AppTypography.monoBadge.copyWith(
                color: colors.textMuted,
                fontSize: 10.5,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((entry) {
            final (code, label) = entry;
            final isSelected = selectedLanguage == code;
            return ChoiceChip(
              label: Text(label),
              selected: isSelected,
              onSelected: (_) => onSelected(code),
              showCheckmark: false,
              selectedColor: colors.primary,
              backgroundColor: colors.card,
              side: BorderSide(
                color: isSelected ? colors.primary : colors.border,
              ),
              shape: const StadiumBorder(),
              labelStyle: AppTypography.caption.copyWith(
                color: isSelected ? colors.onPrimary : colors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            );
          }).toList(growable: false),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _CurrencyChoiceStrip extends StatelessWidget {
  const _CurrencyChoiceStrip({
    required this.currencies,
    required this.selectedCurrency,
    required this.onSelected,
  });

  final List<String> currencies;
  final String selectedCurrency;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 18),
        Text(
          l10n.onboardingCurrencyLabel,
          style: AppTypography.monoBadge.copyWith(
            color: colors.textMuted,
            fontSize: 10.5,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: currencies.map((code) {
            final isSelected = selectedCurrency == code;
            return ChoiceChip(
              label: Text(code),
              selected: isSelected,
              onSelected: (_) => onSelected(code),
              showCheckmark: false,
              selectedColor: colors.primary,
              backgroundColor: colors.card,
              side: BorderSide(
                color: isSelected ? colors.primary : colors.border,
              ),
              shape: const StadiumBorder(),
              labelStyle: AppTypography.monoBadge.copyWith(
                color: isSelected ? colors.onPrimary : colors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            );
          }).toList(growable: false),
        ),
      ],
    );
  }
}

class _OnboardingSlideLayout extends StatelessWidget {
  const _OnboardingSlideLayout({
    required this.visual,
    required this.title,
    required this.body,
    this.topContent,
    this.extraContent,
  });

  final Widget visual;
  final String title;
  final String body;
  final Widget? topContent;
  final Widget? extraContent;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - 28,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (topContent != null) topContent!,
                visual,
                const SizedBox(height: 30),
                Text(
                  title,
                  style: AppTypography.screenTitle.copyWith(
                    color: colors.textPrimary,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: AppTypography.body.copyWith(
                    color: colors.textSecondary,
                    height: 1.55,
                  ),
                ),
                if (extraContent != null) extraContent!,
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PrivateLedgerVisual extends StatelessWidget {
  const _PrivateLedgerVisual();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: colors.border.withValues(alpha: isDark ? 1.0 : 0.8),
        ),
        boxShadow: colors.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(18),
            color: AppColors.lightPrimary,
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F0E6).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    LucideIcons.shieldCheck,
                    size: 20,
                    color: Color(0xFFF5F0E6),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.onboardingLedgerHeader,
                        style: AppTypography.cardTitle.copyWith(
                          color: const Color(0xFFFDFBF7),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.onboardingLedgerSubheader,
                        style: AppTypography.caption.copyWith(
                          color: const Color(0xFFD8EBC3),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightCoralSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.onboardingLedgerBadge,
                    style: AppTypography.monoBadge.copyWith(
                      color: const Color(0xFFFDFBF7),
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _SampleLedgerRow(
            brandKey: 'spotify',
            name: 'Spotify Family',
            cycle: l10n.onboardingSampleSpotifyMeta,
            amount: l10n.onboardingSampleSpotifyAmount,
          ),
          Container(height: 1, color: colors.border),
          _SampleLedgerRow(
            brandKey: 'netflix',
            name: 'Netflix Standard',
            cycle: l10n.onboardingSampleNetflixMeta,
            amount: l10n.onboardingSampleNetflixAmount,
          ),
          Container(height: 1, color: colors.border),
          _SampleLedgerRow(
            brandKey: 'github',
            name: 'GitHub Pro',
            cycle: l10n.onboardingSampleGithubMeta,
            amount: l10n.onboardingSampleGithubAmount,
          ),
          Container(height: 1, color: colors.border),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: <Widget>[
                Icon(
                  LucideIcons.lock,
                  size: 14,
                  color: colors.textMuted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.onboardingLedgerFooter,
                    style: AppTypography.caption.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleLedgerRow extends StatelessWidget {
  const _SampleLedgerRow({
    required this.brandKey,
    required this.name,
    required this.cycle,
    required this.amount,
  });

  final String brandKey;
  final String name;
  final String cycle;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: <Widget>[
          SquircleBadge(
            brandKey: brandKey,
            size: 38,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  cycle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amount,
            style: AppTypography.amountRow.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdownVisual extends StatelessWidget {
  const _CategoryBreakdownVisual();

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: colors.border.withValues(alpha: isDark ? 1.0 : 0.8),
        ),
        boxShadow: colors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.onboardingBreakdownTitle,
                  style: AppTypography.sectionTitle.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                l10n.onboardingBreakdownPeriod,
                style: AppTypography.caption.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _PreviewWavyRow(
            iconKey: 'streaming',
            color: isDark ? AppColors.streamingDark : AppColors.streaming,
            name: l10n.catStreaming,
            subtitle: l10n.onboardingBreakdownStreamingSub,
            amount: l10n.onboardingBreakdownStreamingAmount,
            progress: 0.46,
          ),
          const SizedBox(height: 14),
          _PreviewWavyRow(
            iconKey: 'work',
            color: isDark ? AppColors.cloudDark : AppColors.cloud,
            name: l10n.catProductivity,
            subtitle: l10n.onboardingBreakdownProductivitySub,
            amount: l10n.onboardingBreakdownProductivityAmount,
            progress: 0.34,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: colors.heroFooter,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.onboardingBreakdownTotalLabel,
                    style: AppTypography.caption.copyWith(
                      color: colors.safe,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  l10n.onboardingBreakdownTotalAmount,
                  style: AppTypography.amountRow.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewWavyRow extends StatelessWidget {
  const _PreviewWavyRow({
    required this.iconKey,
    required this.color,
    required this.name,
    required this.subtitle,
    required this.amount,
    required this.progress,
  });

  final String iconKey;
  final Color color;
  final String name;
  final String subtitle;
  final String amount;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    return Row(
      children: <Widget>[
        SquircleBadge(
          categoryIcon: iconKey,
          categoryColor: color,
          size: 40,
          isCircular: true,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          name,
                          style: AppTypography.cardTitle.copyWith(
                            color: colors.textPrimary,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: AppTypography.caption.copyWith(
                            color: colors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    amount,
                    style: AppTypography.amountRow.copyWith(
                      color: colors.textPrimary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              WavyProgressBar(
                value: progress,
                color: color,
                height: 11,
                strokeWidth: 2.4,
                wavelength: 16,
                amplitude: 2.4,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelyReminderVisual extends StatelessWidget {
  const _TimelyReminderVisual();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: colors.border.withValues(alpha: isDark ? 1.0 : 0.8),
        ),
        boxShadow: colors.softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                ExpressiveShapeBadge(
                  shape: ExpressiveShapeKind.scallop,
                  backgroundColor: isDark
                      ? AppColors.darkCoralTint
                      : AppColors.lightCoralBadge,
                  size: 46,
                  child: Icon(
                    LucideIcons.bellRing,
                    size: 20,
                    color: colors.urgent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.onboardingReminderHeader,
                        style: AppTypography.cardTitle.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.onboardingReminderSubheader,
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: colors.border),
          _PreviewReminderRow(
            brandKey: 'netflix',
            name: 'Netflix Standard',
            subtitle: l10n.onboardingSampleDue1Sub,
            amount: l10n.onboardingSampleDue1Amount,
            daysUntilDue: 1,
          ),
          Container(height: 1, color: colors.border),
          _PreviewReminderRow(
            brandKey: 'adobe',
            name: 'Adobe Creative Cloud',
            subtitle: l10n.onboardingSampleDue2Sub,
            amount: l10n.onboardingSampleDue2Amount,
            daysUntilDue: 3,
          ),
        ],
      ),
    );
  }
}

class _PreviewReminderRow extends StatelessWidget {
  const _PreviewReminderRow({
    required this.brandKey,
    required this.name,
    required this.subtitle,
    required this.amount,
    required this.daysUntilDue,
  });

  final String brandKey;
  final String name;
  final String subtitle;
  final String amount;
  final int daysUntilDue;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: <Widget>[
          SquircleBadge(
            brandKey: brandKey,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.cardTitle.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                amount,
                style: AppTypography.amountRow.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              UrgencyPill(daysUntilDue: daysUntilDue),
            ],
          ),
        ],
      ),
    );
  }
}
