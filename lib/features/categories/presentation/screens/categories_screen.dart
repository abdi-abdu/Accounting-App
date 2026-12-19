import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/back_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/list_row_card.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared_models/user_role.dart';
import '../../data/category_repository.dart';
import '../../domain/category.dart';
import '../../domain/category_rules.dart';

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
    // Trigger server pull when the screen opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pullFromServer();
    });
  }

  Future<void> _pullFromServer() async {
    final profile = ref.read(currentProfileProvider).valueOrNull;
    if (profile?.businessId != null) {
      await ref.read(categoryRepositoryProvider).pullFromServer(profile!.businessId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appL10nProvider);
    final profileAsync = ref.watch(currentProfileProvider);
    final theme = Theme.of(context);
    
    // Show loading only while profile is loading
    if (profileAsync.isLoading) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(l10n.categoriesTitle),
        ),
        body: LoadingView(message: l10n.categoriesTitle),
      );
    }

    final profile = profileAsync.valueOrNull;
    final isOwner = profile?.role == UserRole.owner;
    final businessId = profile?.businessId;

    // Watch all categories (not filtered provider)
    final categoriesAsync = businessId == null
        ? const AsyncValue<List<Category>>.data([])
        : ref.watch(_allCategoriesStreamProvider(businessId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.categoriesTitle),
        actions: [
          // Show inactive toggle - icon only on narrow screens
          if (MediaQuery.of(context).size.width >= 400)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.categoryShowInactive,
                  style: theme.textTheme.bodySmall,
                ),
                Switch(
                  value: _showInactive,
                  onChanged: (value) => setState(() => _showInactive = value),
                ),
              ],
            )
          else
            IconButton(
              icon: Icon(_showInactive ? Icons.visibility_off : Icons.visibility),
              tooltip: l10n.categoryShowInactive,
              onPressed: () => setState(() => _showInactive = !_showInactive),
            ),
        ],
      ),
      floatingActionButton: isOwner
          ? FloatingActionButton.extended(
              onPressed: () => _showAddDialog(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.categoryAddButton),
            )
          : null,
      body: categoriesAsync.when(
        loading: () => LoadingView(message: l10n.categoriesTitle),
        error: (err, _) => ErrorView(
          message: err.toString(),
          onRetry: () {
            _pullFromServer();
            if (businessId != null) {
              ref.invalidate(_allCategoriesStreamProvider(businessId));
            }
          },
          retryLabel: l10n.itemsRetryButton,
        ),
        data: (allCategories) {
          if (allCategories.isEmpty) {
            return EmptyState(
              icon: Icons.category_outlined,
              title: isOwner ? l10n.categoriesEmpty : l10n.categoriesEmpty,
              message: isOwner ? l10n.categoriesEmpty : l10n.categoriesEmpty,
            );
          }

          return _CategoriesList(
            categories: allCategories,
            isOwner: isOwner,
            showInactive: _showInactive,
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
// Categories list with section headings when show inactive is ON
// -----------------------------------------------------------------------------

class _CategoriesList extends ConsumerWidget {
  const _CategoriesList({
    required this.categories,
    required this.isOwner,
    required this.showInactive,
  });

  final List<Category> categories;
  final bool isOwner;
  final bool showInactive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final theme = Theme.of(context);

    // Sort categories by name
    final sortedCategories = List<Category>.from(categories)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    // If showInactive is true, group by active/inactive with headings
    if (showInactive) {
      final activeCategories = sortedCategories.where((c) => c.isActive).toList();
      final inactiveCategories = sortedCategories.where((c) => !c.isActive).toList();

      return ListView(
        padding: EdgeInsets.only(
          top: AppTokens.spacing8,
          bottom: isOwner ? 80.0 : AppTokens.spacing16,
        ),
        children: [
          // Active categories section
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spacing16,
              vertical: AppTokens.spacing8,
            ),
            child: Text(
              l10n.itemsActiveHeading(activeCategories.length),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ...activeCategories.map((category) => _CategoryRow(
                category: category,
                isOwner: isOwner,
              )),

          // Inactive categories section
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spacing16,
              vertical: AppTokens.spacing8,
            ),
            child: Text(
              l10n.itemsInactiveHeading(inactiveCategories.length),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (inactiveCategories.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.spacing16,
                vertical: AppTokens.spacing8,
              ),
              child: Text(
                l10n.itemsNoInactiveNote,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.textTheme.bodySmall?.color,
                ),
              ),
            )
          else
            ...inactiveCategories.map((category) => _CategoryRow(
                  category: category,
                  isOwner: isOwner,
                )),
        ],
      );
    }

    // showInactive is false: show categories without headings, only active ones
    final displayedCategories = sortedCategories.where((c) => c.isActive).toList();

    return ListView.builder(
      padding: EdgeInsets.only(
        top: AppTokens.spacing8,
        bottom: isOwner ? 80.0 : AppTokens.spacing16,
      ),
      itemCount: displayedCategories.length,
      itemBuilder: (context, index) {
        final category = displayedCategories[index];
        return _CategoryRow(
          category: category,
          isOwner: isOwner,
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Category list row using ListRowCard
// -----------------------------------------------------------------------------

class _CategoryRow extends ConsumerWidget {
  const _CategoryRow({
    required this.category,
    required this.isOwner,
  });

  final Category category;
  final bool isOwner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final theme = Theme.of(context);

    // Grey out inactive categories
    final textColor = category.isActive ? null : theme.disabledColor;

    // Letter avatar from category name
    final avatarLetter = category.name.isNotEmpty
        ? category.name.substring(0, 1).toUpperCase()
        : '?';

    return ListRowCard(
      leading: CircleAvatar(
        backgroundColor: category.isActive
            ? AppTokens.primaryContainer
            : theme.disabledColor.withValues(alpha: 0.2),
        child: Text(
          avatarLetter,
          style: TextStyle(
            color: category.isActive ? AppTokens.primaryTeal : theme.disabledColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      title: category.name,
      titleStyle: TextStyle(color: textColor),
      trailing: category.isActive
          ? (isOwner
              ? IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l10n.categoryDeactivateTitle,
                  onPressed: () => _showDeactivateDialog(context, ref),
                )
              : null)
          : (isOwner
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusChip(
                      label: l10n.categoryInactiveLabel,
                      variant: StatusVariant.neutral,
                    ),
                    IconButton(
                      icon: const Icon(Icons.restart_alt),
                      tooltip: l10n.categoryReactivateTitle,
                      onPressed: () => _showReactivateDialog(context, ref),
                    ),
                  ],
                )
              : StatusChip(
                  label: l10n.categoryInactiveLabel,
                  variant: StatusVariant.neutral,
                )),
      onTap: (isOwner && category.isActive) ? () => _showRenameDialog(context) : null,
    );
  }

  Future<void> _showRenameDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => _CategoryFormDialog(
        mode: _DialogMode.rename,
        category: category,
      ),
    );
  }

  Future<void> _showDeactivateDialog(BuildContext context, WidgetRef ref) async {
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

  Future<void> _showReactivateDialog(BuildContext context, WidgetRef ref) async {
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
