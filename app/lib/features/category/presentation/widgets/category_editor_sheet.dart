import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/features/category/data/services/category_icon_storage_service.dart';
import 'package:subwise/features/category/domain/entities/category.dart';
import 'package:subwise/features/category/presentation/providers/category_providers.dart';
import 'package:subwise/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';

/// Botanical color swatches selectable for custom categories.
const List<String> categoryColorSwatches = <String>[
  '#2A6856',
  '#9B4253',
  '#395578',
  '#B04324',
  '#5F4B78',
  '#96651A',
  '#2B6270',
  '#57544A',
];

/// Modal sheet for creating a new custom category or editing an existing one,
/// including optional local image icon upload.
///
/// When no custom icon image is uploaded, new custom categories automatically
/// fall back to the "Lainnya" category icon (`more_horiz` / layoutGrid).
class CategoryEditorSheet extends ConsumerStatefulWidget {
  const CategoryEditorSheet({
    this.initialCategory,
    super.key,
  });

  final Category? initialCategory;

  /// Displays the sheet and resolves with the saved category ID, or `null` if
  /// canceled.
  static Future<int?> show(
    BuildContext context, {
    Category? initialCategory,
  }) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => CategoryEditorSheet(initialCategory: initialCategory),
    );
  }

  @override
  ConsumerState<CategoryEditorSheet> createState() =>
      _CategoryEditorSheetState();
}

class _CategoryEditorSheetState extends ConsumerState<CategoryEditorSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final CategoryIconStorageService _iconStorage;

  late String _selectedColorHex;
  String? _customIconPath;
  String? _newlyPickedIconPath;
  String? _errorText;
  bool _isPickingImage = false;
  bool _isSaving = false;
  bool _savedSuccessfully = false;
  bool _initializedLocalizedName = false;

  bool get _isEditing => widget.initialCategory != null;
  bool get _isDefaultCategory => widget.initialCategory?.isDefault ?? false;

  @override
  void initState() {
    super.initState();
    _iconStorage = ref.read(categoryIconStorageServiceProvider);
    final initial = widget.initialCategory;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _selectedColorHex = initial?.colorHex ?? categoryColorSwatches.first;
    _customIconPath = initial?.customIconPath;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedLocalizedName && _isDefaultCategory) {
      _initializedLocalizedName = true;
      _nameController.text = L10nHelpers.categoryName(
        widget.initialCategory!.name,
        context.l10n,
      );
    }
  }

  @override
  void dispose() {
    if (!_savedSuccessfully && _newlyPickedIconPath != null) {
      unawaited(_iconStorage.deleteIconFile(_newlyPickedIconPath));
    }
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _handlePickIcon() async {
    if (_isPickingImage || _isSaving) return;
    setState(() {
      _isPickingImage = true;
      _errorText = null;
    });

    try {
      final path = await _iconStorage.pickAndSaveCategoryIcon();
      if (!mounted) return;
      if (path != null) {
        final previousTemp = _newlyPickedIconPath;
        setState(() {
          _newlyPickedIconPath = path;
          _customIconPath = path;
        });
        if (previousTemp != null && previousTemp != path) {
          unawaited(_iconStorage.deleteIconFile(previousTemp));
        }
      }
    } on FormatException catch (e) {
      if (mounted) {
        setState(() => _errorText = e.message);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _errorText = context.l10n.categoryPickImageError;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  void _handleClearIcon() {
    final temp = _newlyPickedIconPath;
    setState(() {
      _customIconPath = null;
      _newlyPickedIconPath = null;
      _errorText = null;
    });
    if (temp != null) {
      unawaited(_iconStorage.deleteIconFile(temp));
    }
  }

  Future<void> _handleSave() async {
    if (_isSaving || _isPickingImage) return;
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;

    setState(() {
      _isSaving = true;
      _errorText = null;
    });

    final controller = ref.read(categoryActionControllerProvider.notifier);
    final trimmedName = _isDefaultCategory
        ? widget.initialCategory!.name
        : _nameController.text.trim();

    if (!_isEditing) {
      final category = Category(
        name: trimmedName,
        iconName: 'more_horiz',
        colorHex: _selectedColorHex,
        customIconPath: _customIconPath,
        isDefault: false,
      );

      final result = await controller.addCategory(category);
      if (!mounted) return;

      result.fold(
        (failure) => setState(() {
          _isSaving = false;
          _errorText = failure.message;
        }),
        (createdId) {
          _savedSuccessfully = true;
          unawaited(HapticFeedback.lightImpact());
          Navigator.of(context).pop(createdId);
        },
      );
      return;
    }

    final initial = widget.initialCategory!;
    final updated = initial.copyWith(
      name: trimmedName,
      colorHex: _selectedColorHex,
      customIconPath: _customIconPath,
      clearCustomIconPath: _customIconPath == null,
    );

    final result = await controller.updateCategory(
      updated,
      previousCustomIconPath: initial.customIconPath,
    );
    if (!mounted) return;

    result.fold(
      (failure) => setState(() {
        _isSaving = false;
        _errorText = failure.message;
      }),
      (_) {
        _savedSuccessfully = true;
        unawaited(HapticFeedback.lightImpact());
        Navigator.of(context).pop(updated.id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.subwiseColors;
    final l10n = context.l10n;
    final previewIconName = widget.initialCategory?.iconName ?? 'more_horiz';
    final hasCustomIcon =
        _customIconPath != null && _customIconPath!.trim().isNotEmpty;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SettingsSheetContainer(
        title: _isEditing
            ? l10n.categoryEditorEditTitle
            : l10n.categoryEditorCreateTitle,
        subtitle: _isDefaultCategory
            ? l10n.categoryEditorDefaultSubtitle
            : l10n.categoryEditorCustomSubtitle,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 10),
              Center(
                child: Column(
                  children: <Widget>[
                    SquircleBadge(
                      categoryIcon: previewIconName,
                      categoryColor: _selectedColorHex,
                      customIconPath: _customIconPath,
                      size: 64,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        OutlinedButton.icon(
                          onPressed: _isPickingImage ? null : _handlePickIcon,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.primary,
                            side: BorderSide(color: colors.border),
                            minimumSize: const Size(48, 42),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: _isPickingImage
                              ? SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.primary,
                                  ),
                                )
                              : const Icon(LucideIcons.upload, size: 16),
                          label: Text(
                            hasCustomIcon
                                ? l10n.categoryChangeIcon
                                : l10n.categoryUploadIcon,
                            style: AppTypography.caption.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (hasCustomIcon)
                          OutlinedButton.icon(
                            onPressed: _isSaving ? null : _handleClearIcon,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.urgent,
                              side: BorderSide(
                                color: colors.urgent.withValues(alpha: 0.35),
                              ),
                              minimumSize: const Size(48, 42),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(LucideIcons.x, size: 15),
                            label: Text(
                              l10n.categoryRemoveIcon,
                              style: AppTypography.caption.copyWith(
                                color: colors.urgent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isDefaultCategory
                          ? l10n.categoryIconHelperDefault
                          : l10n.categoryIconHelperCustom,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(
                        color: colors.textMuted,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.categoryNameLabel,
                style: AppTypography.caption.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                enabled: !_isDefaultCategory && !_isSaving,
                maxLength: 50,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: l10n.categoryNameHint,
                  counterText: '',
                  helperText:
                      _isDefaultCategory ? l10n.categoryNameLockedHelper : null,
                ),
                validator: (value) {
                  if (_isDefaultCategory) return null;
                  if (value == null || value.trim().isEmpty) {
                    return l10n.categoryNameRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                l10n.categoryAccentColor,
                style: AppTypography.caption.copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: categoryColorSwatches.map((hex) {
                  final swatchColor = SquircleBadge.resolveColor(
                    hex,
                    colors.primary,
                  );
                  final isSelected =
                      hex.toUpperCase() == _selectedColorHex.toUpperCase();
                  return Semantics(
                    button: true,
                    selected: isSelected,
                    label: l10n.categoryPickColorSemantic(hex),
                    child: InkWell(
                      onTap: _isSaving
                          ? null
                          : () {
                              unawaited(HapticFeedback.selectionClick());
                              setState(() => _selectedColorHex = hex);
                            },
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: swatchColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? colors.textPrimary
                                : colors.border,
                            width: isSelected ? 2.5 : 1,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                LucideIcons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(growable: false),
              ),
              if (_errorText != null) ...<Widget>[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.urgentTint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.urgent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    _errorText!,
                    style: AppTypography.caption.copyWith(
                      color: colors.urgent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed:
                      (_isSaving || _isPickingImage) ? null : _handleSave,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isSaving
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.onPrimary,
                          ),
                        )
                      : Text(
                          _isEditing
                              ? l10n.saveChanges
                              : l10n.categorySaveButton,
                          style: AppTypography.cardTitle.copyWith(
                            color: colors.onPrimary,
                          ),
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
