import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/back_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/item_avatar.dart';
import '../../../../core/widgets/list_row_card.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared_models/user_role.dart';
import '../../../categories/data/category_repository.dart';
import '../../../categories/domain/category.dart';
import '../../data/item_repository.dart';
import '../../domain/item.dart';
import '../../domain/item_rules.dart';
import '../widgets/item_form_dialog.dart';

/// Items list screen (UC-05.1, UC-05.2, UC-05.3).
///
/// Shows all active items for the current business.
/// Owner can tap items to edit; Staff rows are read-only.
class ItemsScreen extends ConsumerStatefulWidget {
  const ItemsScreen({super.key});

  @override
  ConsumerState<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends ConsumerState<ItemsScreen> {
  bool _showInactive = false;

  @override
  void initState() {
    super.initState();
    // Pull items from server when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pullFromServer();
    });
  }

  Future<void> _pullFromServer() async {
    final profile = ref.read(currentProfileProvider).valueOrNull;
    if (profile?.businessId != null) {
      await ref.read(itemRepositoryProvider).pullFromServer(profile!.businessId!);
    }
  }

  @override
  Widget build(BuildContext context) {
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
    final theme = Theme.of(context);
    
    // Watch all items or only active based on the toggle
    final itemsAsync = ref.watch(
      _showInactive ? _allItemsStreamProvider : _itemsStreamProvider,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        automaticallyImplyLeading: false,
        title: Text(l10n.itemsTitle),
        actions: [
          // Show inactive toggle - icon only on narrow screens
          if (MediaQuery.of(context).size.width >= 400)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.itemShowInactive,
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
              tooltip: l10n.itemShowInactive,
              onPressed: () => setState(() => _showInactive = !_showInactive),
            ),
        ],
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
            );
          }

          return _ItemsList(
            items: items,
            isOwner: isOwner,
            showInactive: _showInactive,
            onItemTap: (itemId) => _showEditDialog(context, itemId),
            onAddTap: () => _showAddDialog(context),
          );
        },
        loading: () => LoadingView(message: l10n.itemsLoadingMessage),
        error: (err, stack) => ErrorView(
          message: l10n.itemsErrorMessage,
          onRetry: () {
            _pullFromServer();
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
    required this.showInactive,
    required this.onItemTap,
    required this.onAddTap,
  });

  final List<Item> items;
  final bool isOwner;
  final bool showInactive;
  final void Function(String itemId) onItemTap;
  final VoidCallback onAddTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final categoriesAsync = ref.watch(_categoriesStreamProvider);
    final theme = Theme.of(context);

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

    // Sort items by name
    final sortedItems = List<Item>.from(items)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    // If showInactive is true, group by active/inactive with headings
    if (showInactive) {
      final activeItems = sortedItems.where((item) => item.isActive).toList();
      final inactiveItems = sortedItems.where((item) => !item.isActive).toList();

      return ListView(
        padding: EdgeInsets.only(
          top: AppTokens.spacing8,
          bottom: isOwner ? 80.0 : AppTokens.spacing16,
        ),
        children: [
          // Active items section
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spacing16,
              vertical: AppTokens.spacing8,
            ),
            child: Text(
              l10n.itemsActiveHeading(activeItems.length),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ...activeItems.map((item) => _buildItemRow(context, ref, item, categoryMap, l10n, theme)),

          // Inactive items section
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.spacing16,
              vertical: AppTokens.spacing8,
            ),
            child: Text(
              l10n.itemsInactiveHeading(inactiveItems.length),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (inactiveItems.isEmpty)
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
            ...inactiveItems.map((item) => _buildItemRow(context, ref, item, categoryMap, l10n, theme)),
        ],
      );
    }

    // showInactive is false: show items without headings
    return ListView.builder(
      padding: EdgeInsets.only(
        top: AppTokens.spacing8,
        bottom: isOwner ? 80.0 : AppTokens.spacing16,
      ),
      itemCount: sortedItems.length,
      itemBuilder: (context, index) {
        final item = sortedItems[index];
        return _buildItemRow(context, ref, item, categoryMap, l10n, theme);
      },
    );
  }

  Widget _buildItemRow(
    BuildContext context,
    WidgetRef ref,
    Item item,
    Map<String, String> categoryMap,
    AppLocalizations l10n,
    ThemeData theme,
  ) {
    final categoryName = categoryMap[item.categoryId] ?? l10n.itemNoCategoryLabel;

    // Grey out inactive items
    final textColor = item.isActive ? null : theme.disabledColor;

    // Build subtitle with chip for inactive items, using Wrap for proper wrapping
    final Widget subtitleWidget;
    if (item.isActive) {
      subtitleWidget = Text(
        '$categoryName, ${item.unitOfMeasure}',
        style: theme.textTheme.bodySmall?.copyWith(
          color: AppTokens.textMuted,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    } else {
      subtitleWidget = Wrap(
        spacing: AppTokens.spacing8,
        runSpacing: AppTokens.spacing4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          StatusChip(
            label: l10n.itemInactiveLabel,
            variant: StatusVariant.neutral,
          ),
          Text(
            '$categoryName, ${item.unitOfMeasure}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.disabledColor,
            ),
          ),
        ],
      );
    }

    return ListRowCard(
      leading: ItemAvatar(
        name: item.name,
        imagePath: item.imagePath,
        muted: !item.isActive,
      ),
      title: item.name,
      titleStyle: TextStyle(color: textColor),
      subtitle: subtitleWidget,
      trailing: item.isActive
          ? Text(
              '${item.sellingPrice.toDisplayString()} ${l10n.currencySymbol}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTokens.primaryTeal,
              ),
            )
          : (isOwner
              ? IconButton(
                  icon: const Icon(Icons.restart_alt),
                  tooltip: l10n.itemReactivateTitle,
                  onPressed: () => _showReactivateDialog(context, ref, item),
                )
              : null),
      onTap: (isOwner && item.isActive) ? () => onItemTap(item.id) : null,
    );
  }

  Future<void> _showReactivateDialog(
      BuildContext context, WidgetRef ref, Item item) async {
    final l10n = ref.read(appL10nProvider);

    final result = await ref.read(itemRepositoryProvider).reactivateItem(
          item.id,
          item.businessId,
        );

    if (!context.mounted) return;

    if (result is! ItemNameValid) {
      // Show error message
      final errorMessage = switch (result) {
        ItemNameEmpty() => l10n.itemErrorNameEmpty,
        ItemNameTooLong() => l10n.itemErrorNameTooLong,
        ItemNameDuplicate(:final existingName) =>
          l10n.itemReactivateNameConflict(item.name, existingName),
        ItemNameValid() => '',
      };

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }
}

final _itemsStreamProvider = StreamProvider.autoDispose<List<Item>>((ref) {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  if (profile?.businessId == null) {
    return Stream<List<Item>>.value([]);
  }
  return ref.watch(itemRepositoryProvider).watchItems(profile!.businessId!);
});

final _allItemsStreamProvider = StreamProvider.autoDispose<List<Item>>((ref) {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  if (profile?.businessId == null) {
    return Stream<List<Item>>.value([]);
  }
  return ref.watch(itemRepositoryProvider).watchAllItems(profile!.businessId!);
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
