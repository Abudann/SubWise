import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/features/category/domain/entities/category.dart';
import 'package:subwise/features/category/presentation/providers/category_providers.dart';
import 'package:subwise/features/category/presentation/widgets/category_editor_sheet.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';

/// Screen displaying all built-in and custom subscription categories with
/// options to create custom categories, upload custom icons, or delete user
/// categories.
class CategoryManagerScreen extends ConsumerWidget {
  const CategoryManagerScreen({super.key});

  Future<void> _confirmDeleteCategory(
    BuildContext context,
    WidgetRef ref,
    Category category,
  ) async {
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final displayName = L10nHelpers.categoryName(category.name, l10n);
    final onError = Theme.of(context).colorScheme.onError;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          elevation: 0,
          backgroundColor: colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colors.border),
          ),
          title: Text(
            l10n.deleteCategoryTitle,
            style: AppTypography.sectionTitle.copyWith(
              color: colors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            l10n.deleteCategoryBody(displayName),
            style: AppTypography.body.copyWith(
              color: colors.textSecondary,
              fontSize: 13.5,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(
                l10n.cancel,
                style: AppTypography.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: FilledButton.styleFrom(
                elevation: 0,
                backgroundColor: colors.urgent,
                foregroundColor: onError,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(l10n.deleteAction),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final result = await ref
        .read(categoryActionControllerProvider.notifier)
        .deleteCategory(category);

    if (!context.mounted) return;
    result.fold(
      (failure) => context.showSnackBar(failure.message, isError: true),
      (_) => context.showSnackBar(
        context.l10n.categoryDeletedSnackBar(displayName),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    return Scaffold(
      backgroundColor: colors.canvas,
      appBar: AppBar(
        backgroundColor: colors.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          l10n.categoriesTitle,
          style: AppTypography.screenTitle.copyWith(
            color: colors.textPrimary,
            fontSize: 22,
          ),
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Tooltip(
              message: l10n.addCategoryTooltip,
              child: FilledButton.icon(
                onPressed: () => unawaited(CategoryEditorSheet.show(context)),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  minimumSize: const Size(48, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                icon: const Icon(LucideIcons.plus, size: 16),
                label: Text(
                  l10n.newButton,
                  style: AppTypography.caption.copyWith(
                    color: colors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: categoriesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(
              child: Text(
                l10n.categoriesLoadError('$err'),
                style: AppTypography.body.copyWith(color: colors.textSecondary),
              ),
            ),
            data: (categories) {
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (BuildContext context, int index) {
                  final cat = categories[index];
                  final catDisplayName =
                      L10nHelpers.categoryName(cat.name, l10n);
                  return Container(
                    decoration: BoxDecoration(
                      color: colors.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colors.border.withValues(
                          alpha: isDark ? 1.0 : 0.65,
                        ),
                      ),
                      boxShadow: colors.softShadow,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: <Widget>[
                        SquircleBadge(
                          categoryIcon: cat.iconName,
                          categoryColor: cat.colorHex,
                          customIconPath: cat.customIconPath,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                catDisplayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.cardTitle.copyWith(
                                  color: colors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: <Widget>[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cat.isDefault
                                          ? colors.surfaceSubtle
                                          : colors.primaryContainer,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      cat.isDefault
                                          ? l10n.categoryBuiltInBadge
                                          : l10n.categoryCustomBadge,
                                      style: AppTypography.monoBadge.copyWith(
                                        color: cat.isDefault
                                            ? colors.textSecondary
                                            : colors.primary,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ),
                                  if (cat.customIconPath != null &&
                                      cat.customIconPath!.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.surfaceSubtle,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        l10n.categoryCustomIconBadge,
                                        style: AppTypography.monoBadge.copyWith(
                                          color: colors.textSecondary,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => unawaited(
                            CategoryEditorSheet.show(
                              context,
                              initialCategory: cat,
                            ),
                          ),
                          tooltip: l10n.editItemTooltip(catDisplayName),
                          icon: Icon(
                            LucideIcons.pencil,
                            size: 18,
                            color: colors.textSecondary,
                          ),
                        ),
                        if (!cat.isDefault)
                          IconButton(
                            onPressed: () =>
                                _confirmDeleteCategory(context, ref, cat),
                            tooltip: l10n.deleteItemTooltip(catDisplayName),
                            icon: Icon(
                              LucideIcons.trash2,
                              size: 18,
                              color: colors.urgent,
                            ),
                          ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
