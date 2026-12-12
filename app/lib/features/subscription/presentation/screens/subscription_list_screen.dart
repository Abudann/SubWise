import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/features/category/domain/entities/category.dart';
import 'package:subwise/features/category/presentation/providers/category_providers.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';
import 'package:subwise/features/subscription/presentation/widgets/subscription_empty_state.dart';
import 'package:subwise/features/subscription/presentation/widgets/subscription_list_tile.dart';
import 'package:subwise/features/subscription/presentation/widgets/subscription_sort_sheet.dart';

/// Screen displaying all subscriptions, category icon filter chips, search bar,
/// sort sheet, category groupings, and inactive section.
class SubscriptionListScreen extends ConsumerStatefulWidget {
  const SubscriptionListScreen({super.key});

  @override
  ConsumerState<SubscriptionListScreen> createState() =>
      _SubscriptionListScreenState();
}

class _SubscriptionListScreenState
    extends ConsumerState<SubscriptionListScreen> {
  bool _isSearching = false;
  int? _selectedCategoryId;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _debounceTimer;

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {});
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 250), () {
      ref.read(searchQueryProvider.notifier).state = query;
    });
  }

  void _stopSearching() {
    setState(() {
      _isSearching = false;
    });
    _searchController.clear();
    _searchFocusNode.unfocus();
    ref.read(searchQueryProvider.notifier).state = '';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final subscriptionsAsync = ref.watch(subscriptionsStreamProvider);
    final categories =
        ref.watch(categoriesStreamProvider).valueOrNull ?? const <Category>[];
    final activeGrouped = ref.watch(activeGroupedByCategoryProvider);
    final inactiveList = ref.watch(inactiveSubscriptionsProvider);
    final filteredList = ref.watch(filteredSubscriptionsProvider);
    final currentSort = ref.watch(subscriptionSortProvider);
    final searchQuery = ref.watch(searchQueryProvider);

    final visibleActiveGrouped = _selectedCategoryId == null
        ? activeGrouped
        : Map<String, List<dynamic>>.fromEntries(
            activeGrouped.entries
                .map(
                  (entry) => MapEntry(
                    entry.key,
                    entry.value
                        .where((sub) => sub.categoryId == _selectedCategoryId)
                        .toList(),
                  ),
                )
                .where((entry) => entry.value.isNotEmpty),
          );
    final visibleInactiveList = _selectedCategoryId == null
        ? inactiveList
        : inactiveList
            .where((sub) => sub.categoryId == _selectedCategoryId)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                focusNode: _searchFocusNode,
                style: AppTypography.body.copyWith(color: colors.textPrimary),
                decoration: InputDecoration(
                  hintText: l10n.searchHint,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  prefixIcon: Icon(
                    LucideIcons.search,
                    color: colors.primary,
                    size: 19,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(LucideIcons.x, size: 17),
                          tooltip: l10n.clearSearchTooltip,
                          onPressed: () {
                            setState(_searchController.clear);
                            ref.read(searchQueryProvider.notifier).state = '';
                          },
                        )
                      : null,
                ),
                onChanged: _onSearchChanged,
              )
            : Text(l10n.mySubscriptions),
        actions: <Widget>[
          if (_isSearching)
            TextButton(
              onPressed: _stopSearching,
              child: Text(
                l10n.cancel,
                style: AppTypography.caption.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else ...<Widget>[
            _CircleActionButton(
              isDark: isDark,
              tooltip: l10n.searchTooltip,
              onPressed: () {
                setState(() => _isSearching = true);
                _searchFocusNode.requestFocus();
              },
              icon: const Icon(LucideIcons.search, size: 18),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: _CircleActionButton(
                isDark: isDark,
                tooltip: l10n.sortTooltip,
                onPressed: () {
                  unawaited(HapticFeedback.selectionClick());
                  unawaited(SubscriptionSortSheet.show(context));
                },
                icon: Stack(
                  children: <Widget>[
                    const Icon(LucideIcons.arrowUpDown, size: 18),
                    if (currentSort != SubscriptionSortOption.nearestDue)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: colors.accentCoral,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
      body: subscriptionsAsync.when(
        data: (allSubs) {
          if (allSubs.isEmpty) {
            return SubscriptionEmptyState(
              onActionPressed: () =>
                  unawaited(context.push('/subscription/add')),
            );
          }

          if (filteredList.isEmpty && searchQuery.isNotEmpty) {
            return SubscriptionEmptyState(
              isSearch: true,
              onActionPressed: _stopSearching,
            );
          }

          final usedCategoryIds = allSubs
              .map((s) => s.categoryId)
              .whereType<int>()
              .toSet();
          final filterCategories = categories
              .where(
                (cat) => cat.id != null && usedCategoryIds.contains(cat.id),
              )
              .toList(growable: false);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: <Widget>[
              if (filterCategories.isNotEmpty) ...<Widget>[
                _CategoryIconFilterBar(
                  totalCount: allSubs.length,
                  categories: filterCategories,
                  selectedCategoryId: _selectedCategoryId,
                  onSelected: (catId) {
                    unawaited(HapticFeedback.selectionClick());
                    setState(() => _selectedCategoryId = catId);
                  },
                ),
                const SizedBox(height: 12),
              ],

              if (visibleActiveGrouped.isEmpty &&
                  visibleInactiveList.isEmpty &&
                  _selectedCategoryId != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: SubscriptionEmptyState(
                    isSearch: true,
                    onActionPressed: () {
                      setState(() => _selectedCategoryId = null);
                    },
                  ),
                ),

              // Active Subscriptions grouped by Category
              ...activeGrouped.entries
                  .where(
                    (entry) =>
                        _selectedCategoryId == null ||
                        entry.value
                            .any((s) => s.categoryId == _selectedCategoryId),
                  )
                  .map((entry) {
                final categoryName = L10nHelpers.categoryName(entry.key, l10n);
                final items = _selectedCategoryId == null
                    ? entry.value
                    : entry.value
                        .where((s) => s.categoryId == _selectedCategoryId)
                        .toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                      child: Row(
                        children: <Widget>[
                          Text(
                            categoryName.toUpperCase(),
                            style: AppTypography.monoBadge.copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.7,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              items.length.toString(),
                              style: AppTypography.monoBadge.copyWith(
                                color: colors.primary,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ...items.map((sub) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SubscriptionListTile(subscription: sub),
                      );
                    }),
                  ],
                );
              }),

              // Inactive (Paused) Subscriptions Section
              if (visibleInactiveList.isNotEmpty) ...<Widget>[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
                  child: Row(
                    children: <Widget>[
                      Text(
                        l10n.inactiveSectionHeader,
                        style: AppTypography.monoBadge.copyWith(
                          color: colors.textMuted,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          visibleInactiveList.length.toString(),
                          style: AppTypography.monoBadge.copyWith(
                            color: colors.textMuted,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ...visibleInactiveList.map((sub) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SubscriptionListTile(subscription: sub),
                  );
                }),
              ],
              const SizedBox(height: 24),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (err, _) => Center(
          child: Text('Error: $err'),
        ),
      ),
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  const _CircleActionButton({
    required this.isDark,
    required this.tooltip,
    required this.onPressed,
    required this.icon,
  });

  final bool isDark;
  final String tooltip;
  final VoidCallback onPressed;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.card,
        shape: BoxShape.circle,
        border: Border.all(
          color: colors.border.withValues(alpha: isDark ? 1.0 : 0.8),
        ),
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          foregroundColor: colors.primary,
          minimumSize: const Size(42, 42),
        ),
        icon: icon,
      ),
    );
  }
}

/// Horizontal category filter chip bar displaying simple color-matched vector
/// icons (no generic dots) per category.
class _CategoryIconFilterBar extends StatelessWidget {
  const _CategoryIconFilterBar({
    required this.totalCount,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final int totalCount;
  final List<Category> categories;
  final int? selectedCategoryId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          _FilterPill(
            label: l10n.filterAll(totalCount),
            isSelected: selectedCategoryId == null,
            backgroundColor: selectedCategoryId == null
                ? colors.primary
                : colors.card,
            foregroundColor: selectedCategoryId == null
                ? colors.onPrimary
                : colors.textSecondary,
            borderColor: selectedCategoryId == null ? null : colors.border,
            onTap: () => onSelected(null),
          ),
          ...categories.map((cat) {
            final isSelected = selectedCategoryId == cat.id;
            final accent = SquircleBadge.resolveColor(
              cat.colorHex,
              colors.primary,
            );
            final softBg = SquircleBadge.softTintFor(accent, brightness);
            final fg = SquircleBadge.readableForegroundFor(accent, brightness);

            return Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _FilterPill(
                label: L10nHelpers.categoryName(cat.name, l10n),
                icon: SquircleBadge.resolveCategoryIcon(cat.iconName),
                isSelected: isSelected,
                backgroundColor: isSelected ? colors.primary : softBg,
                foregroundColor: isSelected ? colors.onPrimary : fg,
                onTap: () => onSelected(isSelected ? null : cat.id),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
    this.icon,
    this.borderColor,
  });

  final String label;
  final IconData? icon;
  final bool isSelected;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: StadiumBorder(
        side: borderColor != null
            ? BorderSide(color: borderColor!)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: icon != null ? 12 : 14,
            vertical: 8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 14, color: foregroundColor),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                maxLines: 1,
                style: AppTypography.caption.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
