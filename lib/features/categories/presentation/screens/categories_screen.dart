import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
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
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final profileAsync = ref.watch(currentProfileProvider);
    final isOwner = profileAsync.valueOrNull?.role == UserRole.owner;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoriesTitle)),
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
        data: (categories) {
          if (categories.isEmpty) {
            return Center(child: Text(l10n.categoriesEmpty));
          }
          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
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
    return ListTile(
      title: Text(category.name),
      onTap: isOwner
          ? () => _showRenameDialog(context, category)
          : null,
      trailing: isOwner
          ? IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: l10n.categoryDeactivateTitle,
              onPressed: () => _showDeactivateDialog(context, ref, category),
            )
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.categoryDeactivateTitle),
        content: Text(l10n.categoryDeactivateConfirm(category.name)),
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
