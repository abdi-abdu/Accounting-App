import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_form_dialog.dart';
import '../../../../shared_models/user_role.dart';
import '../../../categories/data/category_repository.dart';
import '../../../categories/domain/category.dart';
import '../../data/item_repository.dart';
import '../../domain/units_of_measure.dart';
import '../providers/item_form_controller.dart';

/// Show the item form dialog using AppFormDialog.
///
/// If itemId is null, it's create mode. Otherwise, it's edit mode.
Future<void> showItemFormDialog(BuildContext context, {String? itemId}) {
  // We need to capture l10n from the current context before showing the dialog
  // because the dialog builder context may not have access to Riverpod providers
  final container = ProviderScope.containerOf(context, listen: false);
  final l10n = container.read(appL10nProvider);
  
  return AppFormDialog.showBuilder(
    context: context,
    titleBuilder: (context) {
      return itemId != null ? l10n.itemEditTitle : l10n.itemAddTitle;
    },
    contentBuilder: (context) => _ItemFormContent(itemId: itemId),
    actionsBuilder: (context) {
      return [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.itemCancelButton),
        ),
        Consumer(
          builder: (context, ref, _) {
            return FilledButton(
              key: const Key('item_save_button'),
              onPressed: () => _handleSave(context, ref, l10n),
              child: Text(l10n.itemSaveButton),
            );
          },
        ),
      ];
    },
  );
}

Future<void> _handleSave(BuildContext context, WidgetRef ref, dynamic l10n) async {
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
      case 'itemErrorPriceZero':
        return l10n.itemErrorPriceZero;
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

  if (context.mounted && success) {
    Navigator.of(context).pop();
  }
}

/// Form content widget (stateful for text controllers).
class _ItemFormContent extends ConsumerStatefulWidget {
  const _ItemFormContent({this.itemId});

  final String? itemId;

  @override
  ConsumerState<_ItemFormContent> createState() => _ItemFormContentState();
}

class _ItemFormContentState extends ConsumerState<_ItemFormContent> {
  late final TextEditingController _nameController;
  late final TextEditingController _unitController;
  late final TextEditingController _priceController;
  late final TextEditingController _thresholdController;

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
    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(_categoriesStreamProvider);
    final profileAsync = ref.watch(currentProfileProvider);
    final isOwner = profileAsync.valueOrNull?.role == UserRole.owner;
    final isEditMode = widget.itemId != null;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.spacing16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Name
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing24),
            child: TextField(
              key: const Key('item_name_field'),
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.itemNameLabel,
                hintText: l10n.itemNameHint,
                errorText: formState.nameError,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                ),
              ),
              onChanged: (value) =>
                  ref.read(itemFormControllerProvider.notifier).setName(value),
            ),
          ),
          const SizedBox(height: AppTokens.spacing16),

          // Category dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing24),
            child: categoriesAsync.when(
              data: (allCategories) {
                return _buildCategoryField(context, l10n, theme, formState, allCategories);
              },
              loading: () => const LinearProgressIndicator(),
              error: (err, __) => Text(
                l10n.itemCategoriesLoadError,
                style: const TextStyle(color: AppTokens.error),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spacing16),

          // Unit of measure dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing24),
            child: DropdownButtonFormField<String?>(
              key: const Key('item_unit_field'),
              initialValue: _selectedUnit,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.itemUnitOfMeasureLabel,
                errorText: formState.unitError,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                ),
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
                    ref
                        .read(itemFormControllerProvider.notifier)
                        .setUnitOfMeasure(value);
                  }
                });
              },
            ),
          ),

          // Custom unit text field (shown only when "Other" is selected)
          if (_showCustomUnitField) ...[
            const SizedBox(height: AppTokens.spacing16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing24),
              child: TextField(
                key: const Key('item_custom_unit_field'),
                controller: _unitController,
                decoration: InputDecoration(
                  labelText: l10n.itemUnitCustomLabel,
                  hintText: l10n.itemUnitCustomHint,
                  errorText: formState.unitError,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                  ),
                ),
                onChanged: (value) => ref
                    .read(itemFormControllerProvider.notifier)
                    .setUnitOfMeasure(value),
              ),
            ),
          ],
          const SizedBox(height: AppTokens.spacing16),

          // Selling price
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing24),
            child: TextField(
              key: const Key('item_price_field'),
              controller: _priceController,
              decoration: InputDecoration(
                labelText: l10n.itemSellingPriceLabel(l10n.currencySymbol),
                hintText: l10n.itemSellingPriceHint,
                errorText: formState.priceError,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                ),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) => ref
                  .read(itemFormControllerProvider.notifier)
                  .setSellingPriceText(value),
            ),
          ),
          const SizedBox(height: AppTokens.spacing16),

          // Reorder threshold
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing24),
            child: TextField(
              key: const Key('item_threshold_field'),
              controller: _thresholdController,
              decoration: InputDecoration(
                labelText: l10n.itemReorderThresholdLabel,
                hintText: l10n.itemReorderThresholdHint,
                errorText: formState.thresholdError,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                ),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) => ref
                  .read(itemFormControllerProvider.notifier)
                  .setReorderThresholdText(value),
            ),
          ),

          // Deactivate button (Owner only, edit mode only)
          if (isOwner && isEditMode) ...[
            const SizedBox(height: AppTokens.spacing24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppTokens.spacing24),
              child: Divider(),
            ),
            const SizedBox(height: AppTokens.spacing16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing24),
              child: OutlinedButton.icon(
                key: const Key('item_deactivate_button'),
                onPressed: () => _showDeactivateDialog(context, ref, l10n),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.itemDeactivateFormButton),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTokens.error,
                  side: const BorderSide(color: AppTokens.error),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showDeactivateDialog(BuildContext context, WidgetRef ref, dynamic l10n) async {
    final profile = ref.read(currentProfileProvider).valueOrNull;
    if (profile?.businessId == null) return;

    final formState = ref.read(itemFormControllerProvider);
    if (formState.id == null) return; // Shouldn't happen in edit mode

    // Get the item
    final item = await ref.read(itemRepositoryProvider).getItemById(
          formState.id!,
          profile!.businessId!,
        );
    if (item == null || !context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.itemDeactivateTitle),
        content: Text(l10n.itemDeactivateFormConfirm(item.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.itemCancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTokens.error,
            ),
            child: Text(l10n.itemDeactivateButton),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(itemRepositoryProvider).deactivateItem(
            formState.id!,
            profile.businessId!,
          );
      if (context.mounted) {
        Navigator.of(context).pop(); // Close the form
      }
    }
  }

  Widget _buildCategoryField(
    BuildContext context,
    dynamic l10n,
    ThemeData theme,
    dynamic formState,
    List<Category> allCategories,
  ) {
    final activeCategories =
        allCategories.where((cat) => cat.isActive).toList();

    if (activeCategories.isEmpty) {
      // No active categories - show message and "Create category" button
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            enabled: false,
            decoration: InputDecoration(
              labelText: l10n.itemCategoryLabel,
              hintText: l10n.itemNoCategoriesMessage,
              errorText: formState.categoryError,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppTokens.radiusInput),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.spacing8),
          Text(
            l10n.itemNoCategoriesHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTokens.error,
            ),
          ),
          const SizedBox(height: AppTokens.spacing8),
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          key: const Key('item_category_field'),
          initialValue: formState.categoryId.isEmpty ? null : formState.categoryId,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.itemCategoryLabel,
            errorText: formState.categoryError,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTokens.radiusInput),
            ),
          ),
          hint: Text(l10n.itemCategoryHint),
          items: dropdownItems
              .map((cat) => DropdownMenuItem(
                    value: cat.id,
                    child: cat.isActive
                        ? Text(cat.name)
                        : Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: cat.name,
                                  style: const TextStyle(
                                    color: AppTokens.textMuted,
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${l10n.itemCategoryInactiveLabel}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppTokens.error,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ))
              .toList(),
          onChanged: (value) {
            if (value != null) {
              ref
                  .read(itemFormControllerProvider.notifier)
                  .setCategoryId(value);
            }
          },
        ),
        if (isSelectedCategoryInactive) ...[
          const SizedBox(height: AppTokens.spacing8),
          Text(
            l10n.itemCategoryInactiveCanMove,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppTokens.accentAmber,
            ),
          ),
        ],
      ],
    );
  }
}

final _categoriesStreamProvider = StreamProvider.autoDispose((ref) {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  if (profile?.businessId == null) {
    return Stream<List<Category>>.value([]);
  }
  // Always watch all categories (including inactive) so items with inactive
  // categories can still display their category name in the form.
  return ref
      .watch(categoryRepositoryProvider)
      .watchAllCategories(profile!.businessId!);
});
