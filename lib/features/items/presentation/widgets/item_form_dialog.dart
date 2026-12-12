import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../categories/data/category_repository.dart';
import '../../../categories/domain/category.dart';
import '../../data/item_repository.dart';
import '../../domain/units_of_measure.dart';
import '../providers/item_form_controller.dart';

/// Dialog for creating or editing an item (UC-05.1, UC-05.2).
///
/// If itemId is null, it's create mode. Otherwise, it's edit mode and the
/// form loads the existing item's data on first build.
class ItemFormDialog extends ConsumerStatefulWidget {
  const ItemFormDialog({super.key, this.itemId});

  final String? itemId;

  @override
  ConsumerState<ItemFormDialog> createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends ConsumerState<ItemFormDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _unitController;
  late final TextEditingController _priceController;
  late final TextEditingController _thresholdController;

  bool _isLoading = false;
  String? _selectedUnit; // null means "Other"
  bool _showCustomUnitField = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _unitController = TextEditingController();
    _priceController = TextEditingController();
    _thresholdController = TextEditingController();

    // If edit mode, load the item into the form.
    if (widget.itemId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final profile = ref.read(currentProfileProvider).valueOrNull;
        if (profile?.businessId == null) return;
        
        final item = await ref.read(itemRepositoryProvider).getItemById(
          widget.itemId!,
          profile!.businessId!,
        );
        if (item != null && mounted) {
          ref.read(itemFormControllerProvider.notifier).loadItem(item);
          final state = ref.read(itemFormControllerProvider);
          _nameController.text = state.name;
          _priceController.text = state.sellingPriceText;
          _thresholdController.text = state.reorderThresholdText;
          
          // Check if the unit is a known one or custom
          if (KnownUnits.all.contains(state.unitOfMeasure)) {
            _selectedUnit = state.unitOfMeasure;
            _showCustomUnitField = false;
          } else {
            _selectedUnit = null; // "Other"
            _unitController.text = state.unitOfMeasure;
            _showCustomUnitField = true;
          }
          setState(() {});
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _priceController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appL10nProvider);
    final formState = ref.watch(itemFormControllerProvider);
    final categoriesAsync = ref.watch(_categoriesStreamProvider);

    final isEditMode = widget.itemId != null;

    return AlertDialog(
      title: Text(isEditMode ? l10n.itemEditTitle : l10n.itemAddTitle),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.itemNameLabel,
                  hintText: l10n.itemNameHint,
                  errorText: formState.nameError,
                ),
                onChanged: (value) =>
                    ref.read(itemFormControllerProvider.notifier).setName(value),
              ),
              const SizedBox(height: 16),

              // Category dropdown
              categoriesAsync.when(
                data: (allCategories) {
                  final activeCategories = allCategories.where((cat) => cat.isActive).toList();
                  
                  if (activeCategories.isEmpty) {
                    // No active categories - show message and "Create category" button
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          enabled: false,
                          decoration: InputDecoration(
                            labelText: l10n.itemCategoryLabel,
                            hintText: l10n.itemNoCategoriesMessage,
                            errorText: formState.categoryError,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.itemNoCategoriesHint,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            context.push('/categories');
                          },
                          icon: const Icon(Icons.add),
                          label: Text(l10n.itemCreateCategoryButton),
                        ),
                      ],
                    );
                  }
                  
                  // Find the currently selected category (may be inactive)
                  Category? selectedCategory;
                  if (formState.categoryId.isNotEmpty) {
                    try {
                      selectedCategory = allCategories.firstWhere(
                        (cat) => cat.id == formState.categoryId,
                      );
                    } catch (_) {
                      // Category not found (shouldn't happen, but handle gracefully)
                      selectedCategory = null;
                    }
                  }
                  
                  final isSelectedCategoryInactive = 
                      selectedCategory != null && !selectedCategory.isActive;
                  
                  // Dropdown items: active categories + currently selected if inactive
                  final dropdownItems = <Category>[];
                  if (isSelectedCategoryInactive) {
                    dropdownItems.add(selectedCategory);
                  }
                  dropdownItems.addAll(activeCategories);
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: formState.categoryId.isEmpty ? null : formState.categoryId,
                        decoration: InputDecoration(
                          labelText: l10n.itemCategoryLabel,
                          errorText: formState.categoryError,
                        ),
                        hint: Text(l10n.itemCategoryHint),
                        items: dropdownItems
                            .map((cat) => DropdownMenuItem(
                                  value: cat.id,
                                  child: Row(
                                    children: [
                                      Text(
                                        cat.name,
                                        style: cat.isActive
                                            ? null
                                            : TextStyle(
                                                color: Theme.of(context).disabledColor,
                                              ),
                                      ),
                                      if (!cat.isActive) ...[
                                        const SizedBox(width: 8),
                                        Text(
                                          l10n.itemCategoryInactiveLabel,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Theme.of(context).colorScheme.error,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            ref.read(itemFormControllerProvider.notifier).setCategoryId(value);
                          }
                        },
                      ),
                      if (isSelectedCategoryInactive) ...[
                        const SizedBox(height: 8),
                        Text(
                          l10n.itemCategoryInactiveCanMove,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                      ],
                    ],
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (err, __) => Text(
                  l10n.itemCategoriesLoadError,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
              const SizedBox(height: 16),

              // Unit of measure dropdown
              DropdownButtonFormField<String?>(
                initialValue: _selectedUnit,
                decoration: InputDecoration(
                  labelText: l10n.itemUnitOfMeasureLabel,
                  errorText: formState.unitError,
                ),
                hint: Text(l10n.itemUnitOfMeasureHint),
                items: [
                  ...KnownUnits.all.map((unit) => DropdownMenuItem(
                    value: unit,
                    child: Text(unit),
                  )),
                  DropdownMenuItem(
                    value: null, // null means "Other"
                    child: Text(l10n.itemUnitOtherOption),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedUnit = value;
                    _showCustomUnitField = value == null;
                    if (value != null) {
                      // Known unit selected
                      ref.read(itemFormControllerProvider.notifier)
                          .setUnitOfMeasure(value);
                    }
                  });
                },
              ),
              
              // Custom unit text field (shown only when "Other" is selected)
              if (_showCustomUnitField) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _unitController,
                  decoration: InputDecoration(
                    labelText: l10n.itemUnitCustomLabel,
                    hintText: l10n.itemUnitCustomHint,
                    errorText: formState.unitError,
                  ),
                  onChanged: (value) =>
                      ref.read(itemFormControllerProvider.notifier).setUnitOfMeasure(value),
                ),
              ],
              const SizedBox(height: 16),

              // Selling price
              TextField(
                controller: _priceController,
                decoration: InputDecoration(
                  labelText: l10n.itemSellingPriceLabel(l10n.currencySymbol),
                  hintText: l10n.itemSellingPriceHint,
                  errorText: formState.priceError,
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) =>
                    ref.read(itemFormControllerProvider.notifier).setSellingPriceText(value),
              ),
              const SizedBox(height: 16),

              // Reorder threshold
              TextField(
                controller: _thresholdController,
                decoration: InputDecoration(
                  labelText: l10n.itemReorderThresholdLabel,
                  hintText: l10n.itemReorderThresholdHint,
                  errorText: formState.thresholdError,
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) => ref
                    .read(itemFormControllerProvider.notifier)
                    .setReorderThresholdText(value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.itemCancelButton),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _handleSave,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.itemSaveButton),
        ),
      ],
    );
  }

  Future<void> _handleSave() async {
    setState(() => _isLoading = true);

    final l10n = ref.read(appL10nProvider);
    final controller = ref.read(itemFormControllerProvider.notifier);

    // Validation + submit
    final success = await controller.submit((key) {
      // Localization lookup for validation errors
      switch (key) {
        case 'itemErrorNameEmpty':
          return l10n.itemErrorNameEmpty;
        case 'itemErrorNameTooLong':
          return l10n.itemErrorNameTooLong;
        case 'itemErrorCategoryNotSelected':
          return l10n.itemErrorCategoryNotSelected;
        case 'itemErrorCategoryMustBeActive':
          return l10n.itemErrorCategoryMustBeActive;
        case 'itemErrorUnitEmpty':
          return l10n.itemErrorUnitEmpty;
        case 'itemErrorPriceInvalid':
          return l10n.itemErrorPriceInvalid;
        case 'itemErrorPriceNegative':
          return l10n.itemErrorPriceNegative;
        case 'itemErrorThresholdInvalid':
          return l10n.itemErrorThresholdInvalid;
        case 'itemErrorThresholdNegative':
          return l10n.itemErrorThresholdNegative;
        case 'itemErrorThresholdFractional':
          return l10n.itemErrorThresholdFractional;
        default:
          return '';
      }
    });

    if (mounted) {
      setState(() => _isLoading = false);
      if (success) {
        Navigator.of(context).pop();
      }
    }
  }
}

final _categoriesStreamProvider = StreamProvider.autoDispose((ref) {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  if (profile?.businessId == null) {
    return Stream<List<Category>>.value([]);
  }
  // Always watch all categories (including inactive) so items with inactive
  // categories can still display their category name in the form.
  return ref.watch(categoryRepositoryProvider).watchAllCategories(profile!.businessId!);
});
