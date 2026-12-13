import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/localization/app_l10n_provider.dart';
import '../../../../core/widgets/back_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared_models/money.dart';
import '../../../../shared_models/money_quantity.dart';
import '../../../../shared_models/quantity.dart';
import '../../../../shared_models/user_role.dart';
import '../../../items/data/item_repository.dart';
import '../../../items/domain/item.dart';
import '../../../items/domain/units_of_measure.dart';
import '../../data/stock_repository.dart';
import '../../domain/stock_level.dart';
import '../../domain/stock_rules.dart';
import '../providers/stock_screen_controller.dart';

/// Stock screen (UC-06). Lists items with current stock levels and status.
/// Owner: can add stock and view batch history. Staff: read-only stock levels.
///
/// Hiding UI controls is UX convenience only — RLS and the staff view
/// (stock_batches_staff_view) are the real enforcement (Convention 10).
class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key});

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  @override
  void initState() {
    super.initState();
    // Pull from server when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(stockScreenControllerProvider.notifier).pullFromServer();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appL10nProvider);
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    final isOwner = profile?.role == UserRole.owner;
    
    final itemsAsync = ref.watch(watchActiveItemsProvider(profile?.businessId ?? ''));
    final stockLevelsAsync = ref.watch(watchStockLevelsProvider(profile?.businessId ?? ''));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.stockTitle),
      ),
      body: itemsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (items) {
          if (items.isEmpty) {
            return Center(child: Text(l10n.stockEmpty));
          }

          return stockLevelsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('Error: $error')),
            data: (stockLevels) {
              return ListView.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final stockLevel = stockLevels[item.id] ?? Quantity.zero;
                  
                  // Get unit label (localized if known, otherwise use the raw unit)
                  final unitLabel = _getUnitLabel(l10n, item.unitOfMeasure);
                  
                  // Classify stock status
                  final status = _classifyStatus(stockLevel, item.reorderThreshold);
                  final statusColor = _getStatusColor(status);
                  final statusLabel = _getStatusLabel(l10n, status);

                  return ListTile(
                    title: Text(item.name),
                    subtitle: Text('${stockLevel.toDisplayString()} $unitLabel'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Chip(
                          label: Text(statusLabel),
                          backgroundColor: statusColor,
                          labelStyle: TextStyle(
                            color: status == StockStatus.ok ? Colors.black : Colors.white,
                          ),
                        ),
                        if (isOwner) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            tooltip: l10n.stockAddButton,
                            onPressed: () => _showAddStockDialog(context, ref, item, profile!.id),
                          ),
                          IconButton(
                            icon: const Icon(Icons.history),
                            tooltip: l10n.stockBatchesButton,
                            onPressed: () => _showBatchesDialog(context, ref, item, l10n),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  String _getUnitLabel(AppLocalizations l10n, String unit) {
    final normalized = normalizeUnitOfMeasure(unit);
    switch (normalized) {
      case 'piece': return l10n.itemUnitPiece;
      case 'kg': return l10n.itemUnitKg;
      case 'gram': return l10n.itemUnitGram;
      case 'liter': return l10n.itemUnitLiter;
      case 'ml': return l10n.itemUnitMl;
      case 'meter': return l10n.itemUnitMeter;
      case 'cm': return l10n.itemUnitCm;
      case 'box': return l10n.itemUnitBox;
      case 'pack': return l10n.itemUnitPack;
      case 'bag': return l10n.itemUnitBag;
      case 'bottle': return l10n.itemUnitBottle;
      case 'dozen': return l10n.itemUnitDozen;
      default: return unit; // Custom unit
    }
  }

  StockStatus _classifyStatus(Quantity level, Quantity threshold) {
    if (level.isZero) return StockStatus.outOfStock;
    if (!threshold.isZero && level.milli <= threshold.milli) {
      return StockStatus.low;
    }
    return StockStatus.ok;
  }

  Color _getStatusColor(StockStatus status) {
    switch (status) {
      case StockStatus.outOfStock: return Colors.red;
      case StockStatus.low: return Colors.orange;
      case StockStatus.ok: return Colors.green.shade100;
    }
  }

  String _getStatusLabel(AppLocalizations l10n, StockStatus status) {
    switch (status) {
      case StockStatus.outOfStock: return l10n.stockStatusOutOfStock;
      case StockStatus.low: return l10n.stockStatusLow;
      case StockStatus.ok: return l10n.stockStatusOk;
    }
  }

  void _showAddStockDialog(BuildContext context, WidgetRef ref, item, String userId) {
    final l10n = ref.read(appL10nProvider);
    final controller = ref.read(stockScreenControllerProvider.notifier);
    
    showDialog(
      context: context,
      builder: (context) => AddStockDialog(
        item: item,
        userId: userId,
        l10n: l10n,
        controller: controller,
      ),
    );
  }

  void _showBatchesDialog(BuildContext context, WidgetRef ref, Item item, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (context) => BatchHistoryDialog(
        item: item,
        l10n: l10n,
      ),
    );
  }
}

// Providers for watching data
final watchActiveItemsProvider = StreamProvider.family((ref, String businessId) {
  return ref.watch(itemRepositoryProvider).watchItems(businessId);
});

final watchStockLevelsProvider = StreamProvider.family((ref, String businessId) {
  return ref.watch(stockRepositoryProvider).watchStockLevels(businessId);
});

/// Add stock dialog (Owner only)
class AddStockDialog extends StatefulWidget {
  const AddStockDialog({
    super.key,
    required this.item,
    required this.userId,
    required this.l10n,
    required this.controller,
  });

  final Item item;
  final String userId;
  final AppLocalizations l10n;
  final StockScreenController controller;

  @override
  State<AddStockDialog> createState() => _AddStockDialogState();
}

class _AddStockDialogState extends State<AddStockDialog> {
  final _quantityController = TextEditingController();
  final _costController = TextEditingController();
  String? _quantityError;
  String? _costError;
  Money? _totalCost;

  @override
  void dispose() {
    _quantityController.dispose();
    _costController.dispose();
    super.dispose();
  }

  void _updateTotalCost() {
    final qtyResult = Quantity.parse(_quantityController.text);
    final costResult = Money.parse(_costController.text);
    
    if (qtyResult is QuantityParseSuccess && costResult is MoneyParseSuccess) {
      setState(() {
        _totalCost = costResult.value.timesQuantity(qtyResult.value);
      });
    } else {
      setState(() {
        _totalCost = null;
      });
    }
  }

  Future<void> _save() async {
    setState(() {
      _quantityError = null;
      _costError = null;
    });

    final qtyResult = Quantity.parse(_quantityController.text);
    final costResult = Money.parse(_costController.text);

    // Validate quantity
    if (qtyResult is! QuantityParseSuccess) {
      setState(() {
        _quantityError = widget.l10n.stockErrorQuantityInvalid;
      });
      return;
    }

    // Validate cost
    if (costResult is! MoneyParseSuccess) {
      setState(() {
        _costError = widget.l10n.stockErrorCostInvalid;
      });
      return;
    }

    final result = await widget.controller.addBatch(
      businessId: widget.item.businessId,
      itemId: widget.item.id,
      quantityReceived: qtyResult.value,
      costPerUnit: costResult.value,
      currentUserId: widget.userId,
    );

    if (!mounted) return;

    if (result is AddBatchSuccess) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.l10n.stockAddSuccess)),
      );
    } else if (result is AddBatchValidationFailed) {
      final validation = result.validation;
      if (validation is StockBatchQuantityInvalid) {
        setState(() {
          _quantityError = validation.reason;
        });
      } else if (validation is StockBatchCostInvalid) {
        setState(() {
          _costError = widget.l10n.stockErrorCostZero;
        });
      }
    } else if (result is AddBatchItemInactive) {
      setState(() {
        _quantityError = widget.l10n.stockErrorItemInactive;
      });
    } else if (result is AddBatchItemNotFound) {
      setState(() {
        _quantityError = widget.l10n.stockErrorItemNotFound;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.l10n.stockAddTitle} - ${widget.item.name}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _quantityController,
              decoration: InputDecoration(
                labelText: widget.l10n.stockQuantityLabel,
                hintText: widget.l10n.stockQuantityHint,
                errorText: _quantityError,
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => _updateTotalCost(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _costController,
              decoration: InputDecoration(
                labelText: widget.l10n.stockCostPerUnitLabel(widget.l10n.currencyCode),
                hintText: widget.l10n.stockCostPerUnitHint,
                errorText: _costError,
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => _updateTotalCost(),
            ),
            if (_totalCost != null) ...[
              const SizedBox(height: 16),
              Text(
                widget.l10n.stockTotalCostLabel(_totalCost!.toDisplayString()),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.l10n.stockCancelButton),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(widget.l10n.stockSaveButton),
        ),
      ],
    );
  }
}

/// Batch history dialog (Owner only)
class BatchHistoryDialog extends ConsumerWidget {
  const BatchHistoryDialog({
    super.key,
    required this.item,
    required this.l10n,
  });

  final Item item;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    final batchesAsync = ref.watch(watchBatchesProvider((
      businessId: profile?.businessId ?? '',
      itemId: item.id,
    )));

    return AlertDialog(
      title: Text('${l10n.stockBatchesTitle} - ${item.name}'),
      content: SizedBox(
        width: double.maxFinite,
        child: batchesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
          data: (batches) {
            if (batches.isEmpty) {
              return Center(child: Text(l10n.stockBatchesEmpty));
            }

            return ListView.builder(
              shrinkWrap: true,
              itemCount: batches.length,
              itemBuilder: (context, index) {
                final batch = batches[index];
                final canVoid = !batch.isVoided && !batch.isTouched;
                
                return Card(
                  color: batch.isVoided ? Colors.grey.shade200 : null,
                  child: ListTile(
                    title: Text(
                      '${l10n.stockBatchReceivedLabel}: ${batch.quantityReceived.toDisplayString()}',
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${l10n.stockBatchRemainingLabel}: ${batch.quantityRemaining.toDisplayString()}'),
                        if (batch.costPerUnit != null)
                          Text('${l10n.stockBatchCostLabel}: ${batch.costPerUnit!.toDisplayString()}'),
                        Text(_getBatchStatusLabel(l10n, batch)),
                      ],
                    ),
                    trailing: canVoid && profile?.businessId != null
                        ? IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _voidBatch(context, ref, batch.id, profile!.businessId!),
                          )
                        : null,
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  String _getBatchStatusLabel(AppLocalizations l10n, batch) {
    if (batch.isVoided) return l10n.stockBatchStatusVoided;
    if (batch.isTouched) return l10n.stockBatchStatusPartiallySold;
    return l10n.stockBatchStatusUntouched;
  }

  Future<void> _voidBatch(BuildContext context, WidgetRef ref, String id, String businessId) async {
    final l10n = ref.read(appL10nProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.stockVoidTitle),
        content: Text(l10n.stockVoidConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.stockCancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.stockVoidButton),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final result = await ref.read(stockScreenControllerProvider.notifier).voidBatch(id, businessId);

    if (!context.mounted) return;

    if (result is VoidBatchSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.stockVoidSuccess)),
      );
    } else if (result is VoidBatchCannotVoid) {
      final reason = result.reason;
      final message = reason is CannotVoidAlreadyVoided
          ? l10n.stockVoidErrorAlreadyVoided
          : l10n.stockVoidErrorPartiallyConsumed;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
}

final watchBatchesProvider = StreamProvider.family((ref, ({String businessId, String itemId}) params) {
  return ref.watch(stockRepositoryProvider).watchBatches(params.businessId, params.itemId);
});
