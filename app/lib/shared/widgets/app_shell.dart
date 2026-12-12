import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/theme/app_typography.dart';

/// Shell widget providing a Material 3 Expressive grounded bottom dock with
/// top-level tabs and a prominent centered Forest Squircle quick-add button.
class AppShell extends StatelessWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    if (location.startsWith('/subscriptions')) return 1;
    if (location.startsWith('/categories')) return 2;
    if (location.startsWith('/settings')) return 3;
    return 0;
  }

  void _navigateTab(BuildContext context, String path) {
    unawaited(HapticFeedback.selectionClick());
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    context.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.subwiseColors;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedIndex = _currentIndex(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.card,
          border: Border(
            top: BorderSide(
              color: tokens.border.withValues(alpha: isDark ? 1.0 : 0.85),
            ),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: tokens.cardShadow.withValues(alpha: isDark ? 0.45 : 0.10),
              blurRadius: 20,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _ExpressiveNavItem(
                        icon: LucideIcons.house,
                        label: l10n.navHome,
                        isSelected: selectedIndex == 0,
                        onTap: () => _navigateTab(context, '/'),
                      ),
                    ),
                    Expanded(
                      child: _ExpressiveNavItem(
                        icon: LucideIcons.layers,
                        label: l10n.navSubscriptions,
                        isSelected: selectedIndex == 1,
                        onTap: () => _navigateTab(context, '/subscriptions'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Semantics(
                        button: true,
                        label: l10n.addSubscription,
                        child: Tooltip(
                          message: l10n.addSubscription,
                          child: Material(
                            color: tokens.primary,
                            borderRadius: BorderRadius.circular(18),
                            child: InkWell(
                              onTap: () {
                                unawaited(HapticFeedback.lightImpact());
                                ScaffoldMessenger.maybeOf(context)
                                    ?.hideCurrentSnackBar();
                                unawaited(context.push('/subscription/add'));
                              },
                              borderRadius: BorderRadius.circular(18),
                              child: SizedBox(
                                width: 52,
                                height: 48,
                                child: Icon(
                                  LucideIcons.plus,
                                  size: 23,
                                  color: tokens.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _ExpressiveNavItem(
                        icon: LucideIcons.layoutGrid,
                        label: l10n.navCategories,
                        isSelected: selectedIndex == 2,
                        onTap: () => _navigateTab(context, '/categories'),
                      ),
                    ),
                    Expanded(
                      child: _ExpressiveNavItem(
                        icon: LucideIcons.slidersHorizontal,
                        label: l10n.navSettings,
                        isSelected: selectedIndex == 3,
                        onTap: () => _navigateTab(context, '/settings'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpressiveNavItem extends StatelessWidget {
  const _ExpressiveNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.subwiseColors;
    final activeColor = tokens.primary;
    final inactiveColor = tokens.textMuted;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? tokens.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: AppTypography.caption.copyWith(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? activeColor : inactiveColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
