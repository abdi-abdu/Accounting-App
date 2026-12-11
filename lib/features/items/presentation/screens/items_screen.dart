import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/widgets/back_button.dart';
import '../../data/item_repository.dart';
import '../../domain/item.dart';
import '../widgets/item_form_dialog.dart';

/// Items list screen (UC-05.1, UC-05.2, UC-05.3).
///
/// Shows all active items for the current business, grouped by category.
/// Tapping an item opens the edit dialog. Long-pressing offers deactivate.
class ItemsScreen extends ConsumerWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final itemsAsync = ref.watch(_itemsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.itemsTitle),
      ),
      body: itemsAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(l10n.itemsEmpty));
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return ListTile(
                title: Text(item.name),
                subtitle: Text(
                  '${item.unitOfMeasure} • ${item.sellingPrice.toDisplayString()} ${l10n.currencySymbol}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showEditDialog(context, item.id),
                onLongPress: () => _showDeactivateDialog(context, ref, item.id, item.name),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        tooltip: l10n.itemAddButton,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const ItemFormDialog(),
    );
  }

  void _showEditDialog(BuildContext context, String itemId) {
    showDialog(
      context: context,
      builder: (dialogContext) => ItemFormDialog(itemId: itemId),
    );
  }

  void _showDeactivateDialog(
    BuildContext context,
    WidgetRef ref,
    String itemId,
    String itemName,
  ) {
    final l10n = ref.read(appL10nProvider);
    final profile = ref.read(currentProfileProvider).valueOrNull;
    if (profile?.businessId == null) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.itemDeactivateTitle),
        content: Text(l10n.itemDeactivateConfirm(itemName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.itemCancelButton),
          ),
          FilledButton(
            onPressed: () {
              ref.read(itemRepositoryProvider).deactivateItem(itemId, profile!.businessId!);
              Navigator.of(ctx).pop();
            },
            child: Text(l10n.itemDeactivateButton),
          ),
        ],
      ),
    );
  }
}

final _itemsStreamProvider = StreamProvider.autoDispose((ref) {
  final profile = ref.watch(currentProfileProvider).valueOrNull;
  if (profile?.businessId == null) {
    return Stream<List<Item>>.value([]);
  }
  return ref.watch(itemRepositoryProvider).watchItems(profile!.businessId!);
});
