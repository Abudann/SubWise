import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:subwise/core/extensions/context_extensions.dart';
import 'package:subwise/core/extensions/date_extensions.dart';
import 'package:subwise/core/extensions/number_extensions.dart';
import 'package:subwise/core/l10n/l10n_helpers.dart';
import 'package:subwise/core/theme/app_typography.dart';
import 'package:subwise/core/theme/subwise_colors.dart';
import 'package:subwise/core/utils/currency_amount_input_formatter.dart';
import 'package:subwise/features/category/domain/entities/category.dart';
import 'package:subwise/features/category/presentation/providers/category_providers.dart';
import 'package:subwise/features/category/presentation/widgets/category_editor_sheet.dart';
import 'package:subwise/features/currency/domain/services/currency_converter.dart';
import 'package:subwise/features/notification/data/services/notification_service.dart';
import 'package:subwise/features/notification/presentation/widgets/notification_rationale_sheet.dart';
import 'package:subwise/features/settings/presentation/providers/settings_providers.dart';
import 'package:subwise/features/subscription/domain/entities/subscription.dart';
import 'package:subwise/features/subscription/domain/entities/subscription_preset.dart';
import 'package:subwise/features/subscription/domain/services/billing_calculator.dart';
import 'package:subwise/features/subscription/presentation/providers/subscription_providers.dart';
import 'package:subwise/features/subscription/presentation/widgets/quick_add_presets_bar.dart';
import 'package:subwise/features/subscription/presentation/widgets/squircle_badge.dart';

/// Form screen for creating (US-01, US-16) or editing (US-03) a subscription.
class SubscriptionFormScreen extends ConsumerStatefulWidget {
  const SubscriptionFormScreen({
    this.subscriptionId,
    super.key,
  });

  /// Null in create mode; populated with unique ID in edit mode.
  final int? subscriptionId;

  bool get isEditMode => subscriptionId != null;

  @override
  ConsumerState<SubscriptionFormScreen> createState() =>
      _SubscriptionFormScreenState();
}

class _SubscriptionFormScreenState
    extends ConsumerState<SubscriptionFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  String? _brandKey;
  String _currencyCode = 'IDR';
  BillingCycle _billingCycle = BillingCycle.monthly;
  DateTime _startDate = DateTime.now();
  int? _selectedCategoryId;
  bool _notifyEnabled = true;
  int _notifyDaysBefore = DefaultReminderDaysNotifier.defaultDays;
  bool _isActive = true;
  bool _isHydrated = false;
  Subscription? _editingSubscription;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, now.day);
    if (!widget.isEditMode) {
      final preferredCurrency = ref.read(primaryCurrencyProvider);
      if (supportedCurrencies.contains(preferredCurrency)) {
        _currencyCode = preferredCurrency;
      }
      _notifyDaysBefore = ref.read(defaultReminderDaysProvider);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _hydrateFromSubscription(Subscription sub) {
    if (_isHydrated) return;
    _isHydrated = true;
    _editingSubscription = sub;
    _nameController.text = sub.name;
    _notesController.text = sub.notes ?? '';
    _brandKey = sub.brandKey;
    _currencyCode = supportedCurrencies.contains(sub.currencyCode)
        ? sub.currencyCode
        : 'IDR';
    _amountController.text = _formatEditableAmount(sub.amount, _currencyCode);
    _billingCycle = sub.billingCycle;
    _startDate = DateTime(
      sub.startDate.year,
      sub.startDate.month,
      sub.startDate.day,
    );
    _selectedCategoryId = sub.categoryId;
    _notifyEnabled = sub.notifyEnabled;
    _notifyDaysBefore = sub.notifyDaysBefore;
    _isActive = sub.isActive;
  }

  String _formatEditableAmount(double amount, String currencyCode) {
    return CurrencyAmountInputFormatter.formatAmount(amount, currencyCode);
  }

  double? _parseAmount(String raw, [String? currencyCode]) {
    return CurrencyAmountInputFormatter.parseAmount(
      raw,
      currencyCode ?? _currencyCode,
    );
  }

  DateTime get _calculatedNextBillingDate {
    return BillingCalculator.calculateNextBillingDate(
      startDate: _startDate,
      cycle: _billingCycle,
      billingAnchor: _startDate.day,
    );
  }

  void _applyPreset(SubscriptionPreset preset) {
    final categories = ref.read(categoriesStreamProvider).valueOrNull;
    var matchedCategoryId = _selectedCategoryId;

    if (categories != null && categories.isNotEmpty) {
      for (final cat in categories) {
        if (cat.name.toLowerCase() == preset.categoryName.toLowerCase()) {
          matchedCategoryId = cat.id;
          break;
        }
      }
    }

    setState(() {
      _nameController.text = preset.name;
      _brandKey = preset.brandKey;
      _currencyCode = supportedCurrencies.contains(preset.currencyCode)
          ? preset.currencyCode
          : 'IDR';
      _amountController.text = _formatEditableAmount(
        preset.defaultAmount,
        _currencyCode,
      );
      _billingCycle = preset.billingCycle;
      _selectedCategoryId = matchedCategoryId;
    });
  }

  Future<void> _pickStartDate() async {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2015),
      lastDate: DateTime(now.year + 5, 12, 31),
      helpText: l10n.pickStartDateHelp,
      cancelText: l10n.cancel,
      confirmText: l10n.selectAction,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: colors.primary,
                  onPrimary: colors.onPrimary,
                  surface: colors.card,
                  onSurface: colors.textPrimary,
                ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _startDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _openNewCategorySheet() async {
    final newCategoryId = await CategoryEditorSheet.show(context);
    if (newCategoryId != null && mounted) {
      setState(() {
        _selectedCategoryId = newCategoryId;
      });
    }
  }

  Future<void> _handleSubmit() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;

    final parsedAmount = _parseAmount(_amountController.text);
    if (parsedAmount == null || parsedAmount <= 0) {
      _showErrorSnackBar(context.l10n.invalidPrice);
      return;
    }

    if (!widget.isEditMode && _notifyEnabled && _isActive) {
      final notifService = ref.read(notificationServiceProvider);
      final hasPermission = await notifService.hasPermission();
      final rationaleShown = ref.read(notificationRationaleShownProvider);
      if (!hasPermission && !rationaleShown && mounted) {
        final agreed = await NotificationRationaleSheet.show(context);
        await ref
            .read(notificationRationaleShownProvider.notifier)
            .markShown();
        if (agreed) {
          await notifService.requestPermission();
        }
        if (!mounted) return;
      }
    }

    final categories = ref.read(categoriesStreamProvider).valueOrNull ?? [];
    Category? selectedCategory;
    if (_selectedCategoryId != null) {
      for (final cat in categories) {
        if (cat.id == _selectedCategoryId) {
          selectedCategory = cat;
          break;
        }
      }
    }

    final trimmedNotes = _notesController.text.trim();
    final nextBilling = _calculatedNextBillingDate;

    final sub = Subscription(
      id: widget.subscriptionId,
      name: _nameController.text.trim(),
      brandKey: _brandKey,
      amount: parsedAmount,
      currencyCode: _currencyCode,
      billingCycle: _billingCycle,
      billingAnchor: _startDate.day,
      startDate: _startDate,
      nextBillingDate: nextBilling,
      categoryId: _selectedCategoryId,
      categoryName:
          selectedCategory?.name ?? _editingSubscription?.categoryName,
      categoryIcon:
          selectedCategory?.iconName ?? _editingSubscription?.categoryIcon,
      categoryColor:
          selectedCategory?.colorHex ?? _editingSubscription?.categoryColor,
      categoryCustomIconPath: selectedCategory?.customIconPath ??
          _editingSubscription?.categoryCustomIconPath,
      notifyEnabled: _notifyEnabled,
      notifyDaysBefore: _notifyDaysBefore,
      isActive: _isActive,
      notes: trimmedNotes.isEmpty ? null : trimmedNotes,
    );

    final controller = ref.read(subscriptionActionControllerProvider.notifier);
    final result = widget.isEditMode
        ? await controller.updateSubscription(sub)
        : await controller.addSubscription(sub);

    if (!mounted) return;

    result.fold(
      (failure) => _showErrorSnackBar(failure.message),
      (_) {
        unawaited(HapticFeedback.lightImpact());
        context
          ..showSnackBar(context.l10n.savedSuccess)
          ..pop();
      },
    );
  }

  void _showErrorSnackBar(String message) {
    context.showSnackBar(message, isError: true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<SubWiseColors>()!;
    final l10n = context.l10n;
    final dateLocale = context.dateLocale;

    if (widget.isEditMode && !_isHydrated) {
      final existing =
          ref.watch(subscriptionDetailProvider(widget.subscriptionId!));
      if (existing != null) {
        _hydrateFromSubscription(existing);
      }
    }

    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final actionState = ref.watch(subscriptionActionControllerProvider);
    final isSubmitting = actionState.isLoading;

    final previewNext = _calculatedNextBillingDate;
    final parsedPreviewAmount = _parseAmount(_amountController.text) ?? 0;
    final monthlyPreview = BillingCalculator.toMonthlyAmount(
      parsedPreviewAmount,
      _billingCycle,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditMode ? l10n.editSubscription : l10n.addSubscription,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: <Widget>[
              // Quick-Add Presets Bar (always visible at top of form)
              QuickAddPresetsBar(
                selectedBrandKey: _brandKey,
                onPresetSelected: _applyPreset,
              ),
              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // 1. Service Name Field
                    Text(
                      l10n.serviceName,
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        hintText: l10n.serviceNameHint,
                        prefixIcon: _brandKey != null
                            ? Padding(
                                padding: const EdgeInsets.all(8),
                                child: SquircleBadge(
                                  brandKey: _brandKey,
                                  size: 28,
                                ),
                              )
                            : null,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return l10n.requiredField;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),

                    // 2. Price and Currency Row
                    Text(
                      l10n.priceAndCurrency,
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 7,
                          child: TextFormField(
                            controller: _amountController,
                            keyboardType:
                                CurrencyAmountInputFormatter.isZeroDecimal(
                              _currencyCode,
                            )
                                    ? TextInputType.number
                                    : const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                            inputFormatters: <TextInputFormatter>[
                              CurrencyAmountInputFormatter(
                                currencyCode: _currencyCode,
                              ),
                            ],
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              hintText: '0',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.requiredField;
                              }
                              final num = _parseAmount(value);
                              if (num == null || num <= 0) {
                                return l10n.invalidPrice;
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<String>(
                            value: _currencyCode,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 15,
                              ),
                            ),
                            dropdownColor: colors.card,
                            items: supportedCurrencies.map((code) {
                              return DropdownMenuItem<String>(
                                value: code,
                                child: Text(
                                  code,
                                  style: AppTypography.monoBadge.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (newCode) {
                              if (newCode != null && newCode != _currencyCode) {
                                final currentVal = _parseAmount(
                                  _amountController.text,
                                  _currencyCode,
                                );
                                setState(() {
                                  _currencyCode = newCode;
                                  if (currentVal != null && currentVal > 0) {
                                    final formatted = _formatEditableAmount(
                                      currentVal,
                                      newCode,
                                    );
                                    _amountController.value = TextEditingValue(
                                      text: formatted,
                                      selection: TextSelection.collapsed(
                                        offset: formatted.length,
                                      ),
                                    );
                                  }
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // 3. Billing Cycle Segmented Control
                    Text(
                      l10n.billingCycle,
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<BillingCycle>(
                      segments: <ButtonSegment<BillingCycle>>[
                        ButtonSegment<BillingCycle>(
                          value: BillingCycle.weekly,
                          label: Text(l10n.cycleWeekly),
                        ),
                        ButtonSegment<BillingCycle>(
                          value: BillingCycle.monthly,
                          label: Text(l10n.cycleMonthly),
                        ),
                        ButtonSegment<BillingCycle>(
                          value: BillingCycle.yearly,
                          label: Text(l10n.cycleYearly),
                        ),
                      ],
                      selected: {_billingCycle},
                      onSelectionChanged: (newSelection) {
                        unawaited(HapticFeedback.selectionClick());
                        setState(() => _billingCycle = newSelection.first);
                      },
                      style: ButtonStyle(
                        elevation: const WidgetStatePropertyAll(0),
                        backgroundColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? colors.primaryContainer
                              : colors.card,
                        ),
                        foregroundColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? colors.primary
                              : colors.textSecondary,
                        ),
                        side: WidgetStatePropertyAll(
                          BorderSide(color: colors.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 4. Start Date & Computed Next Due Date
                    Text(
                      l10n.startDate,
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: _pickStartDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.border),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              LucideIcons.calendar,
                              size: 18,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    _startDate.toFormattedDate(
                                      locale: dateLocale,
                                    ),
                                    style: AppTypography.body.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    l10n.nextDuePreview(
                                      previewNext.toFormattedDate(
                                        locale: dateLocale,
                                      ),
                                    ),
                                    style: AppTypography.caption.copyWith(
                                      color: colors.textSecondary,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              LucideIcons.calendarClock,
                              size: 18,
                              color: colors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 5. Category Dropdown
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            l10n.categoryLabel,
                            style: AppTypography.caption.copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: TextButton.icon(
                            onPressed: _openNewCategorySheet,
                            style: TextButton.styleFrom(
                              foregroundColor: colors.primary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: const Size(48, 36),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(LucideIcons.plus, size: 14),
                            label: Text(
                              l10n.newCategoryAction,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    categoriesAsync.when(
                      data: (categories) {
                        final hasSelected = _selectedCategoryId != null &&
                            categories
                                .any((cat) => cat.id == _selectedCategoryId);
                        return DropdownButtonFormField<int>(
                          isExpanded: true,
                          value: hasSelected ? _selectedCategoryId : null,
                          decoration: InputDecoration(
                            hintText: l10n.selectCategoryHint,
                          ),
                          dropdownColor: colors.card,
                          items: categories.map((cat) {
                            return DropdownMenuItem<int>(
                              value: cat.id,
                              child: Row(
                                children: [
                                  SquircleBadge(
                                    categoryIcon: cat.iconName,
                                    categoryColor: cat.colorHex,
                                    customIconPath: cat.customIconPath,
                                    size: 24,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      L10nHelpers.categoryName(cat.name, l10n),
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.body.copyWith(
                                        color: colors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (newId) {
                            setState(() => _selectedCategoryId = newId);
                          },
                          validator: (val) {
                            if (val == null) {
                              return l10n.categoryRequiredError;
                            }
                            return null;
                          },
                        );
                      },
                      loading: () => const LinearProgressIndicator(),
                      error: (err, _) => Text('Error: $err'),
                    ),
                    const SizedBox(height: 18),

                    // 6. Reminder Settings
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Icon(
                                LucideIcons.bell,
                                color: colors.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  l10n.enableReminder,
                                  style: AppTypography.cardTitle.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                              Switch(
                                value: _notifyEnabled,
                                activeColor: colors.primary,
                                onChanged: (val) {
                                  setState(() => _notifyEnabled = val);
                                },
                              ),
                            ],
                          ),
                          if (_notifyEnabled) ...[
                            const Divider(height: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.remindBeforeLabel,
                                  style: AppTypography.caption.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: DefaultReminderDaysNotifier
                                      .allowedDays
                                      .map((days) {
                                    final isSelected =
                                        _notifyDaysBefore == days;
                                    final label = L10nHelpers.reminderChip(
                                      days,
                                      l10n,
                                    );
                                    return ChoiceChip(
                                      label: Text(label),
                                      selected: isSelected,
                                      onSelected: (_) {
                                        setState(
                                          () => _notifyDaysBefore = days,
                                        );
                                      },
                                      selectedColor:
                                          colors.primaryContainer,
                                      labelStyle:
                                          AppTypography.caption.copyWith(
                                        color: isSelected
                                            ? colors.primary
                                            : colors.textSecondary,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 7. Notes Field
                    Text(
                      l10n.notesLabel,
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: l10n.notesHint,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // 8. Cost Estimate Pill
                    if (parsedPreviewAmount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.monthlyEquivalentColon,
                                style: AppTypography.caption.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              monthlyPreview.toCurrencyString(
                                currencyCode: _currencyCode,
                              ),
                              style: AppTypography.cardTitle.copyWith(
                                color: colors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 28),

                    // 9. Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: isSubmitting ? null : _handleSubmit,
                        style: FilledButton.styleFrom(
                          elevation: 0,
                          backgroundColor: colors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                widget.isEditMode
                                    ? l10n.saveChanges
                                    : l10n.saveSubscription,
                                style: AppTypography.cardTitle.copyWith(
                                  color: colors.onPrimary,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
