import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/services/image_processing_service.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_form_dialog.dart';
import '../../../../shared_models/user_role.dart';
import '../../../categories/data/category_repository.dart';
import '../../../categories/domain/category.dart';
import '../../data/item_repository.dart';
import '../../data/item_storage_service.dart';
import '../../domain/units_of_measure.dart';
import '../providers/item_form_controller.dart';
import '../providers/item_photo_controller.dart';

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

          // Photo section (Owner only, edit mode only - cannot upload photo for unsaved items)
          if (isOwner && isEditMode) ...[
            const SizedBox(height: AppTokens.spacing24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppTokens.spacing24),
              child: Divider(),
            ),
            const SizedBox(height: AppTokens.spacing16),
            _ItemPhotoSection(itemId: widget.itemId!),
          ],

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

/// Photo section widget for edit mode.
///
/// Allows Owner to add, replace, or remove a single photo per item.
/// Uses ItemPhotoCoordinator for all photo operations.
class _ItemPhotoSection extends ConsumerWidget {
  const _ItemPhotoSection({required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final theme = Theme.of(context);
    final photoState = ref.watch(itemPhotoControllerProvider);
    final profileAsync = ref.watch(currentProfileProvider);
    final businessId = profileAsync.valueOrNull?.businessId;

    if (businessId == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Section title
          Text(
            l10n.itemPhotoSectionTitle,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppTokens.spacing12),

          // Photo preview or placeholder
          _buildPhotoPreview(context, ref, l10n, businessId),
          const SizedBox(height: AppTokens.spacing16),

          // Status message
          if (photoState.status != ItemPhotoOperationStatus.idle)
            _buildStatusMessage(l10n, theme, photoState),

          // Action buttons
          _buildActionButtons(context, ref, l10n, businessId, photoState),
        ],
      ),
    );
  }

  Widget _buildPhotoPreview(
    BuildContext context,
    WidgetRef ref,
    dynamic l10n,
    String businessId,
  ) {
    final photoState = ref.watch(itemPhotoControllerProvider);
    final itemAsync = ref.watch(_itemFutureProvider(itemId));

    return itemAsync.when(
      data: (item) {
        final hasPhoto = item?.imagePath != null;
        final hasPending = photoState.pendingPhotoBytes != null;

        if (hasPending) {
          // Show pending photo preview
          return Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              border: Border.all(color: AppTokens.primaryTeal),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTokens.radiusCard),
              child: Image.memory(
                photoState.pendingPhotoBytes!,
                fit: BoxFit.cover,
              ),
            ),
          );
        } else if (hasPhoto) {
          // Show current photo - guard against null imagePath
          final imagePath = item?.imagePath;
          if (imagePath == null) {
            // Safety check: if imagePath is null but hasPhoto was true,
            // it means we're in a rebuild after removal. Show placeholder.
            return _buildPlaceholder(l10n);
          }

          // Key by imagePath to ensure FutureBuilder is recreated when path changes.
          // This cancels any pending signed URL request for the old path.
          return FutureBuilder<ItemSignedUrlResult>(
            key: ValueKey(imagePath),
            future: ref
                .read(itemStorageServiceProvider)
                .getSignedUrl(imagePath),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                    color: AppTokens.cardBackground,
                  ),
                  child: const Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasData && snapshot.data is ItemSignedUrlSuccess) {
                final signedUrl = (snapshot.data as ItemSignedUrlSuccess).url;
                return Container(
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                    border: Border.all(color: AppTokens.cardOutline),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                    child: Image.network(
                      signedUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildPlaceholder(l10n),
                    ),
                  ),
                );
              }

              return _buildPlaceholder(l10n);
            },
          );
        } else {
          // No photo
          return _buildPlaceholder(l10n);
        }
      },
      loading: () => Container(
        height: 200,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
          color: AppTokens.cardBackground,
        ),
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => _buildPlaceholder(l10n),
    );
  }

  Widget _buildPlaceholder(dynamic l10n) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        color: AppTokens.cardBackground,
        border: Border.all(color: AppTokens.cardOutline),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.image_outlined,
              size: 48,
              color: AppTokens.textMuted,
            ),
            const SizedBox(height: AppTokens.spacing8),
            Text(
              l10n.itemPhotoPlaceholder,
              style: const TextStyle(color: AppTokens.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusMessage(
    dynamic l10n,
    ThemeData theme,
    ItemPhotoState photoState,
  ) {
    Color color;
    String message;

    switch (photoState.status) {
      case ItemPhotoOperationStatus.processing:
        color = AppTokens.textMuted;
        message = l10n.itemPhotoProcessing;
        break;
      case ItemPhotoOperationStatus.uploading:
        color = AppTokens.primaryTeal;
        message = l10n.itemPhotoUploading;
        break;
      case ItemPhotoOperationStatus.success:
        color = AppTokens.success;
        message = l10n.itemPhotoSuccess;
        break;
      case ItemPhotoOperationStatus.error:
        color = AppTokens.error;
        message = photoState.errorMessage ?? l10n.itemPhotoError;
        break;
      case ItemPhotoOperationStatus.idle:
        return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.spacing12),
      child: Row(
        children: [
          if (photoState.status == ItemPhotoOperationStatus.processing ||
              photoState.status == ItemPhotoOperationStatus.uploading)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            )
          else
            Icon(
              photoState.status == ItemPhotoOperationStatus.success
                  ? Icons.check_circle_outline
                  : Icons.error_outline,
              size: 16,
              color: color,
            ),
          const SizedBox(width: AppTokens.spacing8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    dynamic l10n,
    String businessId,
    ItemPhotoState photoState,
  ) {
    final itemAsync = ref.watch(_itemFutureProvider(itemId));
    final item = itemAsync.valueOrNull;
    final hasPhoto = item?.imagePath != null;
    final hasPending = photoState.pendingPhotoBytes != null;
    final isProcessing = photoState.status == ItemPhotoOperationStatus.processing ||
        photoState.status == ItemPhotoOperationStatus.uploading;

    if (hasPending) {
      // Show Upload and Cancel buttons
      return Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: isProcessing
                  ? null
                  : () => _handleUpload(context, ref, businessId),
              icon: const Icon(Icons.upload),
              label: Text(l10n.itemPhotoUploadButton),
            ),
          ),
          const SizedBox(width: AppTokens.spacing12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: isProcessing ? null : () => _handleCancelPending(ref),
              icon: const Icon(Icons.close),
              label: Text(l10n.itemPhotoCancelButton),
            ),
          ),
        ],
      );
    } else if (hasPhoto) {
      // Show Change and Remove buttons
      return Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: isProcessing ? null : () => _handlePickPhoto(context, ref),
              icon: const Icon(Icons.edit),
              label: Text(l10n.itemPhotoChangeButton),
            ),
          ),
          const SizedBox(width: AppTokens.spacing12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: isProcessing
                  ? null
                  : () => _handleRemove(context, ref, l10n, businessId),
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.itemPhotoRemoveButton),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTokens.error,
                side: const BorderSide(color: AppTokens.error),
              ),
            ),
          ),
        ],
      );
    } else {
      // Show Add Photo button
      return FilledButton.icon(
        onPressed: isProcessing ? null : () => _handlePickPhoto(context, ref),
        icon: const Icon(Icons.add_photo_alternate),
        label: Text(l10n.itemPhotoAddButton),
      );
    }
  }

  Future<void> _handlePickPhoto(BuildContext context, WidgetRef ref) async {
    final l10n = ref.read(appL10nProvider);

    // On web, camera is not supported, so go directly to gallery
    if (kIsWeb) {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null && context.mounted) {
        await _processPickedImage(context, ref, pickedFile);
      }
      return;
    }

    // On mobile platforms, show bottom sheet to select camera or gallery
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.itemPhotoSourceCamera),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.itemPhotoSourceGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null || !context.mounted) return;

    // Pick image
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile == null) return;

    await _processPickedImage(context, ref, pickedFile);
  }

  Future<void> _processPickedImage(
    BuildContext context,
    WidgetRef ref,
    XFile pickedFile,
  ) async {
    final l10n = ref.read(appL10nProvider);

    // Read bytes
    final bytes = await pickedFile.readAsBytes();

    // Process image (compress to JPEG, max 1MB)
    ref.read(itemPhotoControllerProvider.notifier).setStatus(
          ItemPhotoOperationStatus.processing,
        );

    try {
      final result = await ref
          .read(imageProcessingServiceProvider)
          .processImage(bytes);

      if (result is ImageProcessingSuccess) {
        ref.read(itemPhotoControllerProvider.notifier).setPendingPhoto(result.jpegBytes);
      } else {
        final failure = result as ImageProcessingFailure;
        ref.read(itemPhotoControllerProvider.notifier).setError(
              failure.message,
            );
      }
    } catch (e) {
      ref.read(itemPhotoControllerProvider.notifier).setError(
            l10n.itemPhotoErrorProcessing,
          );
    }
  }

  void _handleCancelPending(WidgetRef ref) {
    ref.read(itemPhotoControllerProvider.notifier).reset();
  }

  Future<void> _handleUpload(
    BuildContext context,
    WidgetRef ref,
    String businessId,
  ) async {
    final photoBytes = ref.read(itemPhotoControllerProvider).pendingPhotoBytes;

    if (photoBytes == null) return;

    ref.read(itemPhotoControllerProvider.notifier).setStatus(
          ItemPhotoOperationStatus.uploading,
        );

    try {
      await ref.read(itemPhotoControllerProvider.notifier).uploadPhoto(
            businessId: businessId,
            itemId: itemId,
            jpegBytes: photoBytes,
          );

      // Success - invalidate item provider to refresh photo preview
      ref.invalidate(_itemFutureProvider(itemId));

      // Clear pending photo and show success message
      ref.read(itemPhotoControllerProvider.notifier).setStatus(
            ItemPhotoOperationStatus.success,
          );

      // Reset to idle after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (context.mounted) {
          ref.read(itemPhotoControllerProvider.notifier).reset();
        }
      });
    } catch (e) {
      ref.read(itemPhotoControllerProvider.notifier).setError(
            e.toString(),
          );
    }
  }

  Future<void> _handleRemove(
    BuildContext context,
    WidgetRef ref,
    dynamic l10n,
    String businessId,
  ) async {
    // Confirm removal
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.itemPhotoRemoveConfirmTitle),
        content: Text(l10n.itemPhotoRemoveConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.itemPhotoCancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppTokens.error,
            ),
            child: Text(l10n.itemPhotoRemoveButton),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    ref.read(itemPhotoControllerProvider.notifier).setStatus(
          ItemPhotoOperationStatus.uploading,
        );

    try {
      await ref.read(itemPhotoControllerProvider.notifier).removePhoto(
            businessId: businessId,
            itemId: itemId,
          );

      // Success - invalidate item provider to refresh photo preview
      ref.invalidate(_itemFutureProvider(itemId));

      ref.read(itemPhotoControllerProvider.notifier).setStatus(
            ItemPhotoOperationStatus.success,
          );

      // Reset to idle after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (context.mounted) {
          ref.read(itemPhotoControllerProvider.notifier).reset();
        }
      });
    } catch (e) {
      ref.read(itemPhotoControllerProvider.notifier).setError(
            e.toString(),
          );
    }
  }
}

/// Provider to fetch a single item by ID.
final _itemFutureProvider = FutureProvider.family<dynamic, String>((ref, itemId) async {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  if (profile?.businessId == null) return null;

  return ref.read(itemRepositoryProvider).getItemById(
        itemId,
        profile!.businessId!,
      );
});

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
