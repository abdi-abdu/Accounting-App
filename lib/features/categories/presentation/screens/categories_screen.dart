import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/widgets/back_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared_models/user_role.dart';
import '../../data/category_repository.dart';
import '../../domain/category.dart';
import '../../domain/category_rules.dart';
import '../providers/categories_providers.dart';

/// UC-04: Manage Item Categories.
///
/// Role-aware rendering:
///   Owner — sees the full list + add button + rename (tap) + deactivate.
///   Staff  — sees the list only, with no write controls.
///
/// NOTE: these UI controls are a UX convenience only. The real enforcement
/// is server-side RLS (see baseline migration §11 and categories policies).
/// A staff user who bypasses the UI would be rejected by Supabase.
class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  bool _showInactive = false;

  @override
  void initState() {
    super.initState();
    // Trigger server pull when the screen opens. The result is watched via
    // categoryPullProvider — errors are silently swallowed in the repository.
    ref.read(categoryPullProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appL10nProvider);
    final profileAsync = ref.watch(currentProfileProvider);
    final businessId = profileAsync.valueOrNull?.businessId;
    final isOwner = profileAsync.valueOrNull?.role == UserRole.owner;

    // Watch all categories (not filtered provider)
    final categoriesAsync = businessId == null
        ? const AsyncValue<List<Category>>.data([])
        : ref.watch(_allCategoriesStreamProvider(businessId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.categoriesTitle),
        actions: [
          // Show inactive toggle
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.categoryShowInactive,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Switch(
                  value: _showInactive,
                  onChanged: (value) => setState(() => _showInactive = value),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: isOwner
          ? FloatingActionButton(
              tooltip: l10n.categoryAddButton,
              onPressed: () => _showAddDialog(context),
              child: const Icon(Icons.add),
            )
          : null,
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (allCategories) {
          // Filter based on toggle
          final displayedCategories = _showInactive
              ? allCategories
              : allCategories.where((c) => c.isActive).toList();

          if (displayedCategories.isEmpty) {
            return Center(child: Text(l10n.categoriesEmpty));
          }
          return ListView.builder(
            itemCount: displayedCategories.length,
            itemBuilder: (context, index) {
              final category = displayedCategories[index];
              return _CategoryTile(
                category: category,
                isOwner: isOwner,
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => const _CategoryFormDialog(
        mode: _DialogMode.add,
        category: null,
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Category list tile
// -----------------------------------------------------------------------------

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({
    required this.category,
    required this.isOwner,
  });

  final Category category;
  final bool isOwner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final textStyle = category.isActive
        ? null
        : TextStyle(color: Theme.of(context).disabledColor);

    return ListTile(
      title: Row(
        children: [
          Expanded(
            child: Text(
              category.name,
              style: textStyle,
            ),
          ),
          if (!category.isActive) ...[
            const SizedBox(width: 8),
            Text(
              l10n.categoryInactiveLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ],
        ],
      ),
      onTap: isOwner
          ? () => _showRenameDialog(context, category)
          : null,
      trailing: isOwner
          ? (category.isActive
              ? IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l10n.categoryDeactivateTitle,
                  onPressed: () => _showDeactivateDialog(context, ref, category),
                )
              : IconButton(
                  icon: const Icon(Icons.restart_alt),
                  tooltip: l10n.categoryReactivateTitle,
                  onPressed: () => _showReactivateDialog(context, ref, category),
                ))
          : null,
    );
  }

  Future<void> _showRenameDialog(BuildContext context, Category category) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => _CategoryFormDialog(
        mode: _DialogMode.rename,
        category: category,
      ),
    );
  }

  Future<void> _showDeactivateDialog(
      BuildContext context, WidgetRef ref, Category category) async {
    final l10n = ref.read(appL10nProvider);
    
    // Count items in this category before showing dialog.
    final itemCount = await ref.read(categoryRepositoryProvider)
        .countActiveItemsInCategory(category.id);
    
    if (!context.mounted) return;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.categoryDeactivateTitle),
        content: Text(
          itemCount > 0
              ? l10n.categoryDeactivateConfirmWithCount(category.name, itemCount)
              : l10n.categoryDeactivateConfirm(category.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.categoryCancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.categoryDeactivateButton),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(categoryRepositoryProvider).deactivate(
            id: category.id,
            businessId: category.businessId,
          );
    }
  }

  Future<void> _showReactivateDialog(
      BuildContext context, WidgetRef ref, Category category) async {
    final l10n = ref.read(appL10nProvider);

    final result = await ref.read(categoryRepositoryProvider).reactivate(
          id: category.id,
          businessId: category.businessId,
        );

    if (!context.mounted) return;

    if (result is! CategoryNameValid) {
      // Show error message
      final errorMessage = switch (result) {
        CategoryNameEmpty() => l10n.categoryErrorEmpty,
        CategoryNameTooLong() => l10n.categoryErrorTooLong,
        CategoryNameDuplicate(:final existingName) =>
          l10n.categoryReactivateConflict(category.name, existingName),
        CategoryNameValid() => '',
      };

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }
}

// -----------------------------------------------------------------------------
// Add / rename dialog
// -----------------------------------------------------------------------------

enum _DialogMode { add, rename }

class _CategoryFormDialog extends ConsumerStatefulWidget {
  const _CategoryFormDialog({
    required this.mode,
    required this.category,
  });

  final _DialogMode mode;
  final Category? category;

  @override
  ConsumerState<_CategoryFormDialog> createState() =>
      _CategoryFormDialogState();
}

class _CategoryFormDialogState extends ConsumerState<_CategoryFormDialog> {
  late final TextEditingController _nameController;
  bool _isLoading = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.category?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _localizeError(CategoryValidationResult result, AppLocalizations l10n) {
    return switch (result) {
      CategoryNameEmpty() => l10n.categoryErrorEmpty,
      CategoryNameTooLong() => l10n.categoryErrorTooLong,
      CategoryNameDuplicate(:final existingName) =>
        l10n.categoryErrorDuplicate(existingName),
      CategoryNameValid() => '',
    };
  }

  Future<void> _submit() async {
    final l10n = ref.read(appL10nProvider);
    final profileAsync = ref.read(currentProfileProvider);
    final businessId = profileAsync.valueOrNull?.businessId;
    if (businessId == null) return;

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    final repo = ref.read(categoryRepositoryProvider);
    final CategoryValidationResult result;

    if (widget.mode == _DialogMode.add) {
      result = await repo.add(
        businessId: businessId,
        name: _nameController.text,
      );
    } else {
      result = await repo.rename(
        id: widget.category!.id,
        businessId: businessId,
        newName: _nameController.text,
      );
    }

    if (!mounted) return;

    if (result is CategoryNameValid) {
      Navigator.of(context).pop();
    } else {
      setState(() {
        _isLoading = false;
        _errorText = _localizeError(result, l10n);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appL10nProvider);
    final title = widget.mode == _DialogMode.add
        ? l10n.categoryAddTitle
        : l10n.categoryRenameTitle;

    return AlertDialog(
      title: Text(title),
      content: TextField(
        controller: _nameController,
        autofocus: true,
        decoration: InputDecoration(
          labelText: l10n.categoryNameLabel,
          hintText: l10n.categoryNameHint,
          errorText: _errorText,
        ),
        onSubmitted: (_) => _isLoading ? null : _submit(),
      ),
      actions: [
        TextButton(
          onPressed:
              _isLoading ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.categoryCancelButton),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.categorySaveButton),
        ),
      ],
    );
  }
}


// Provider for all categories (active + inactive)
final _allCategoriesStreamProvider =
    StreamProvider.autoDispose.family<List<Category>, String>((ref, businessId) {
  return ref.watch(categoryRepositoryProvider).watchAllCategories(businessId);
});
