import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/item_avatar.dart';
import '../../../../core/widgets/list_row_card.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../shared_models/user_role.dart';
import '../../../categories/data/category_repository.dart';
import '../../../categories/domain/category.dart';
import '../../data/item_repository.dart';
import '../../domain/item.dart';
import '../widgets/item_form_dialog.dart';

/// Items list screen (UC-05.1, UC-05.2, UC-05.3).
///
/// Shows all active items for the current business.
/// Owner can tap items to edit; Staff rows are read-only.
class ItemsScreen extends ConsumerWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final profileAsync = ref.watch(currentProfileProvider);
    
    // Show loading only while profile is loading
    if (profileAsync.isLoading) {
      return Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(l10n.itemsTitle),
        ),
        body: LoadingView(message: l10n.itemsLoadingMessage),
      );
    }

    final profile = profileAsync.valueOrNull;
    final isOwner = profile?.role == UserRole.owner;
    final itemsAsync = ref.watch(_itemsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(l10n.itemsTitle),
      ),
      body: itemsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.inventory_2_outlined,
              title: isOwner ? l10n.itemsEmptyOwner : l10n.itemsEmptyStaff,
              message: isOwner
                  ? l10n.itemsEmptyOwnerMessage
                  : l10n.itemsEmptyStaffMessage,
              action: isOwner
                  ? FilledButton.icon(
                      onPressed: () => _showAddDialog(context),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.itemAddButton),
                    )
                  : null,
            );
          }

          return _ItemsList(
            items: items,
            isOwner: isOwner,
            onItemTap: (itemId) => _showEditDialog(context, itemId),
            onAddTap: () => _showAddDialog(context),
          );
        },
        loading: () => LoadingView(message: l10n.itemsLoadingMessage),
        error: (err, stack) => ErrorView(
          message: l10n.itemsErrorMessage,
          onRetry: () {
            ref.invalidate(_itemsStreamProvider);
          },
          retryLabel: l10n.itemsRetryButton,
        ),
      ),
      floatingActionButton: isOwner
          ? FloatingActionButton.extended(
              onPressed: () => _showAddDialog(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.itemAddButton),
            )
          : null,
    );
  }

  void _showAddDialog(BuildContext context) {
    showItemFormDialog(context);
  }

  void _showEditDialog(BuildContext context, String itemId) {
    showItemFormDialog(context, itemId: itemId);
  }
}

/// Separate widget that loads categories independently of the items list.
/// Items are never hidden due to categories loading or being empty.
class _ItemsList extends ConsumerWidget {
  const _ItemsList({
    required this.items,
    required this.isOwner,
    required this.onItemTap,
    required this.onAddTap,
  });

  final List<Item> items;
  final bool isOwner;
  final void Function(String itemId) onItemTap;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final categoriesAsync = ref.watch(_categoriesStreamProvider);

    // Build category map (may be empty or still loading - that's OK)
    final categoryMap = <String, String>{};
    if (categoriesAsync.hasValue) {
      for (final cat in categoriesAsync.value!) {
        categoryMap[cat.id] = cat.name;
      }
    }

    if (kDebugMode) {
      debugPrint('[items] list: ${items.length} from db, ${items.length} shown');
    }

    return ListView.builder(
      padding: EdgeInsets.only(
        top: AppTokens.spacing8,
        bottom: isOwner ? 80.0 : AppTokens.spacing16,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final categoryName = categoryMap[item.categoryId] ?? l10n.itemNoCategoryLabel;

        return ListRowCard(
          leading: ItemAvatar(name: item.name),
          title: item.name,
          subtitle: '$categoryName, ${item.unitOfMeasure}',
          trailing: Text(
            '${item.sellingPrice.toDisplayString()} ${l10n.currencySymbol}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTokens.primaryTeal,
                ),
          ),
          onTap: isOwner ? () => onItemTap(item.id) : null,
        );
      },
    );
  }
}

final _itemsStreamProvider = StreamProvider.autoDispose<List<Item>>((ref) {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  if (profile?.businessId == null) {
    return Stream<List<Item>>.value([]);
  }
  return ref.watch(itemRepositoryProvider).watchItems(profile!.businessId!);
});

final _categoriesStreamProvider =
    StreamProvider.autoDispose<List<Category>>((ref) {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  if (profile?.businessId == null) {
    return Stream<List<Category>>.value([]);
  }
  return ref
      .watch(categoryRepositoryProvider)
      .watchAllCategories(profile!.businessId!);
});
