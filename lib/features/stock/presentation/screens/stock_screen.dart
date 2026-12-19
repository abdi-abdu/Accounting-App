import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../core/layout/breakpoints.dart';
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
    final profileAsync = ref.watch(currentProfileProvider);

    // Show loading only while profile is loading
    if (profileAsync.isLoading) {
      return Scaffold(
        appBar: AppBar(
          leading: const AppBackButton(),
          title: Text(l10n.stockTitle),
        ),
        body: LoadingView(message: l10n.stockTitle),
      );
    }

    final profile = profileAsync.valueOrNull;
    final isOwner = profile?.role == UserRole.owner;
    final businessId = profile?.businessId ?? '';

    final itemsAsync = ref.watch(watchActiveItemsProvider(businessId));
    final stockLevelsAsync = ref.watch(watchStockLevelsProvider(businessId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(l10n.stockTitle),
      ),
      body: itemsAsync.when(
        loading: () => LoadingView(message: l10n.stockTitle),
        error: (error, stack) => ErrorView(
          message: 'Error: $error',
          onRetry: () {
            ref.read(stockScreenControllerProvider.notifier).pullFromServer();
            ref.invalidate(watchActiveItemsProvider(businessId));
            ref.invalidate(watchStockLevelsProvider(businessId));
          },
          retryLabel: l10n.itemsRetryButton,
        ),
        data: (items) {
          if (items.isEmpty) {
            return EmptyState(
              icon: Icons.inventory_2_outlined,
              title: l10n.stockEmpty,
              message: l10n.stockEmpty,
            );
          }

          return stockLevelsAsync.when(
            loading: () => LoadingView(message: l10n.stockTitle),
            error: (error, stack) => ErrorView(
              message: 'Error: $error',
              onRetry: () {
                ref.read(stockScreenControllerProvider.notifier).pullFromServer();
                ref.invalidate(watchStockLevelsProvider(businessId));
              },
              retryLabel: l10n.itemsRetryButton,
            ),
            data: (stockLevels) {
              return _StockList(
                items: items,
                stockLevels: stockLevels,
                isOwner: isOwner,
                profile: profile!,
              );
            },
          );
        },
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Stock list
// -----------------------------------------------------------------------------

class _StockList extends ConsumerWidget {
  const _StockList({
    required this.items,
    required this.stockLevels,
    required this.isOwner,
    required this.profile,
  });

  final List<Item> items;
  final Map<String, Quantity> stockLevels;
  final bool isOwner;
  final CurrentProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Sort items by name
    final sortedItems = List<Item>.from(items)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return ListView.builder(
      padding: const EdgeInsets.only(
        top: AppTokens.spacing8,
        bottom: AppTokens.spacing16,
      ),
      itemCount: sortedItems.length,
      itemBuilder: (context, index) {
        final item = sortedItems[index];
        final stockLevel = stockLevels[item.id] ?? Quantity.zero;

        return _StockRow(
          item: item,
          stockLevel: stockLevel,
          isOwner: isOwner,
          profile: profile,
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Stock row using ListRowCard
// -----------------------------------------------------------------------------

class _StockRow extends ConsumerWidget {
  const _StockRow({
    required this.item,
    required this.stockLevel,
    required this.isOwner,
    required this.profile,
  });

  final Item item;
  final Quantity stockLevel;
  final bool isOwner;
  final CurrentProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);

    // Get unit label (localized if known, otherwise use the raw unit)
    final unitLabel = _getUnitLabel(l10n, item.unitOfMeasure);

    // Classify stock status
    final status = _classifyStatus(stockLevel, item.reorderThreshold);

    // Trailing content: Status chip + (Owner only) add and batches buttons
    // At very narrow widths (< 360), show only the add button to avoid overflow
    // Status goes in subtitle with bullet separator
    Widget? trailing;
    if (isOwner) {
      // Check if we're at a very narrow width
      final screenWidth = MediaQuery.of(context).size.width;
      if (screenWidth < 360) {
        // Very narrow: show only add button in trailing
        trailing = IconButton(
          icon: const Icon(Icons.add_circle_outline),
          tooltip: l10n.stockAddButton,
          onPressed: () => _showAddStockDialog(context, ref),
        );
      } else if (screenWidth < 500) {
        // Narrow: show add and batches, status in subtitle
        trailing = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              tooltip: l10n.stockAddButton,
              onPressed: () => _showAddStockDialog(context, ref),
            ),
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: l10n.stockBatchesButton,
              onPressed: () => _showBatchesDialog(context, ref),
            ),
          ],
        );
      } else {
        // Wider screens: show all in trailing
        trailing = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatusChip(
              label: _getStatusLabel(l10n, status),
              variant: _getStatusVariant(status),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              tooltip: l10n.stockAddButton,
              onPressed: () => _showAddStockDialog(context, ref),
            ),
            IconButton(
              icon: const Icon(Icons.history),
              tooltip: l10n.stockBatchesButton,
              onPressed: () => _showBatchesDialog(context, ref),
            ),
          ],
        );
      }
    } else {
      // Staff: only status chip
      trailing = StatusChip(
        label: _getStatusLabel(l10n, status),
        variant: _getStatusVariant(status),
      );
    }

    // Build subtitle with quantity and unit, plus status at narrow widths for Owner
    final screenWidth = MediaQuery.of(context).size.width;
    final subtitle = (isOwner && screenWidth < 500)
        ? '${stockLevel.toDisplayString()} $unitLabel • ${_getStatusLabel(l10n, status)}'
        : '${stockLevel.toDisplayString()} $unitLabel';

    return ListRowCard(
      leading: ItemAvatar(name: item.name),
      title: item.name,
      subtitle: subtitle,
      trailing: trailing,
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

  StatusVariant _getStatusVariant(StockStatus status) {
    switch (status) {
      case StockStatus.outOfStock: return StatusVariant.danger;
      case StockStatus.low: return StatusVariant.warning;
      case StockStatus.ok: return StatusVariant.ok;
    }
  }

  String _getStatusLabel(AppLocalizations l10n, StockStatus status) {
    switch (status) {
      case StockStatus.outOfStock: return l10n.stockStatusOutOfStock;
      case StockStatus.low: return l10n.stockStatusLow;
      case StockStatus.ok: return l10n.stockStatusOk;
    }
  }

  void _showAddStockDialog(BuildContext context, WidgetRef ref) {
    final isCompact = context.isCompact;

    if (isCompact) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => _AddStockFullScreen(
            item: item,
            profile: profile,
          ),
          fullscreenDialog: true,
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => _AddStockDialog(
          item: item,
          profile: profile,
        ),
      );
    }
  }

  void _showBatchesDialog(BuildContext context, WidgetRef ref) {
    final isCompact = context.isCompact;

    if (isCompact) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => _BatchHistoryFullScreen(
            item: item,
            profile: profile,
          ),
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => _BatchHistoryDialog(
          item: item,
          profile: profile,
        ),
      );
    }
  }
}

// Providers for watching data
final watchActiveItemsProvider = StreamProvider.family((ref, String businessId) {
  return ref.watch(itemRepositoryProvider).watchItems(businessId);
});

final watchStockLevelsProvider = StreamProvider.family((ref, String businessId) {
  return ref.watch(stockRepositoryProvider).watchStockLevels(businessId);
});

// -----------------------------------------------------------------------------
// Add stock dialog (Owner only)
// -----------------------------------------------------------------------------

class _AddStockDialog extends ConsumerStatefulWidget {
  const _AddStockDialog({
    required this.item,
    required this.profile,
  });

  final Item item;
  final CurrentProfile profile;

  @override
  ConsumerState<_AddStockDialog> createState() => _AddStockDialogState();
}

class _AddStockDialogState extends ConsumerState<_AddStockDialog> {
  final _quantityController = TextEditingController();
  final _costController = TextEditingController();
  String? _quantityError;
  String? _costError;
  Money? _totalCost;
  bool _isLoading = false;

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
    final l10n = ref.read(appL10nProvider);

    setState(() {
      _quantityError = null;
      _costError = null;
      _isLoading = true;
    });

    final qtyResult = Quantity.parse(_quantityController.text);
    final costResult = Money.parse(_costController.text);

    // Validate quantity
    if (qtyResult is! QuantityParseSuccess) {
      setState(() {
        _quantityError = l10n.stockErrorQuantityInvalid;
        _isLoading = false;
      });
      return;
    }

    // Validate cost
    if (costResult is! MoneyParseSuccess) {
      setState(() {
        _costError = l10n.stockErrorCostInvalid;
        _isLoading = false;
      });
      return;
    }

    final result = await ref.read(stockScreenControllerProvider.notifier).addBatch(
          businessId: widget.item.businessId,
          itemId: widget.item.id,
          quantityReceived: qtyResult.value,
          costPerUnit: costResult.value,
          currentUserId: widget.profile.id,
        );

    if (!mounted) return;

    if (result is AddBatchSuccess) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.stockAddSuccess)),
      );
    } else if (result is AddBatchValidationFailed) {
      final validation = result.validation;
      if (validation is StockBatchQuantityInvalid) {
        setState(() {
          _quantityError = validation.reason;
          _isLoading = false;
        });
      } else if (validation is StockBatchCostInvalid) {
        setState(() {
          _costError = l10n.stockErrorCostZero;
          _isLoading = false;
        });
      }
    } else if (result is AddBatchItemInactive) {
      setState(() {
        _quantityError = l10n.stockErrorItemInactive;
        _isLoading = false;
      });
    } else if (result is AddBatchItemNotFound) {
      setState(() {
        _quantityError = l10n.stockErrorItemNotFound;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appL10nProvider);

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppTokens.maxDialogWidth,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTokens.spacing24),
              child: Text(
                '${l10n.stockAddTitle} - ${widget.item.name}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spacing24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _quantityController,
                      decoration: InputDecoration(
                        labelText: l10n.stockQuantityLabel,
                        hintText: l10n.stockQuantityHint,
                        errorText: _quantityError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => _updateTotalCost(),
                    ),
                    const SizedBox(height: AppTokens.spacing16),
                    TextField(
                      controller: _costController,
                      decoration: InputDecoration(
                        labelText: l10n.stockCostPerUnitLabel(l10n.currencyCode),
                        hintText: l10n.stockCostPerUnitHint,
                        errorText: _costError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => _updateTotalCost(),
                    ),
                    if (_totalCost != null) ...[
                      const SizedBox(height: AppTokens.spacing16),
                      Text(
                        l10n.stockTotalCostLabel(_totalCost!.toDisplayString()),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTokens.primaryTeal,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.spacing16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                    child: Text(l10n.stockCancelButton),
                  ),
                  const SizedBox(width: AppTokens.spacing8),
                  FilledButton(
                    onPressed: _isLoading ? null : _save,
                    child: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.stockSaveButton),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Add stock full screen (compact widths)
// -----------------------------------------------------------------------------

class _AddStockFullScreen extends ConsumerStatefulWidget {
  const _AddStockFullScreen({
    required this.item,
    required this.profile,
  });

  final Item item;
  final CurrentProfile profile;

  @override
  ConsumerState<_AddStockFullScreen> createState() => _AddStockFullScreenState();
}

class _AddStockFullScreenState extends ConsumerState<_AddStockFullScreen> {
  final _quantityController = TextEditingController();
  final _costController = TextEditingController();
  String? _quantityError;
  String? _costError;
  Money? _totalCost;
  bool _isLoading = false;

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
    final l10n = ref.read(appL10nProvider);

    setState(() {
      _quantityError = null;
      _costError = null;
      _isLoading = true;
    });

    final qtyResult = Quantity.parse(_quantityController.text);
    final costResult = Money.parse(_costController.text);

    // Validate quantity
    if (qtyResult is! QuantityParseSuccess) {
      setState(() {
        _quantityError = l10n.stockErrorQuantityInvalid;
        _isLoading = false;
      });
      return;
    }

    // Validate cost
    if (costResult is! MoneyParseSuccess) {
      setState(() {
        _costError = l10n.stockErrorCostInvalid;
        _isLoading = false;
      });
      return;
    }

    final result = await ref.read(stockScreenControllerProvider.notifier).addBatch(
          businessId: widget.item.businessId,
          itemId: widget.item.id,
          quantityReceived: qtyResult.value,
          costPerUnit: costResult.value,
          currentUserId: widget.profile.id,
        );

    if (!mounted) return;

    if (result is AddBatchSuccess) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.stockAddSuccess)),
      );
    } else if (result is AddBatchValidationFailed) {
      final validation = result.validation;
      if (validation is StockBatchQuantityInvalid) {
        setState(() {
          _quantityError = validation.reason;
          _isLoading = false;
        });
      } else if (validation is StockBatchCostInvalid) {
        setState(() {
          _costError = l10n.stockErrorCostZero;
          _isLoading = false;
        });
      }
    } else if (result is AddBatchItemInactive) {
      setState(() {
        _quantityError = l10n.stockErrorItemInactive;
        _isLoading = false;
      });
    } else if (result is AddBatchItemNotFound) {
      setState(() {
        _quantityError = l10n.stockErrorItemNotFound;
        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appL10nProvider);

    return PopScope(
      canPop: !_isLoading,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: l10n.formCloseTooltip,
            onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          ),
          title: Text('${l10n.stockAddTitle} - ${widget.item.name}'),
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTokens.spacing16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _quantityController,
                      decoration: InputDecoration(
                        labelText: l10n.stockQuantityLabel,
                        hintText: l10n.stockQuantityHint,
                        errorText: _quantityError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => _updateTotalCost(),
                    ),
                    const SizedBox(height: AppTokens.spacing16),
                    TextField(
                      controller: _costController,
                      decoration: InputDecoration(
                        labelText: l10n.stockCostPerUnitLabel(l10n.currencyCode),
                        hintText: l10n.stockCostPerUnitHint,
                        errorText: _costError,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => _updateTotalCost(),
                    ),
                    if (_totalCost != null) ...[
                      const SizedBox(height: AppTokens.spacing16),
                      Text(
                        l10n.stockTotalCostLabel(_totalCost!.toDisplayString()),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppTokens.primaryTeal,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Sticky bottom action row
            Container(
              decoration: const BoxDecoration(
                color: AppTokens.cardBackground,
                border: Border(
                  top: BorderSide(
                    color: AppTokens.cardOutline,
                    width: 1,
                  ),
                ),
              ),
              padding: const EdgeInsets.all(AppTokens.spacing16),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                      child: Text(l10n.stockCancelButton),
                    ),
                    const SizedBox(width: AppTokens.spacing8),
                    FilledButton(
                      onPressed: _isLoading ? null : _save,
                      child: _isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.stockSaveButton),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Batch history dialog (Owner only)
// -----------------------------------------------------------------------------

class _BatchHistoryDialog extends ConsumerWidget {
  const _BatchHistoryDialog({
    required this.item,
    required this.profile,
  });

  final Item item;
  final CurrentProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final batchesAsync = ref.watch(watchBatchesProvider((
      businessId: profile.businessId!,
      itemId: item.id,
    )));

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppTokens.maxDialogWidth,
          maxHeight: 600,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTokens.spacing24),
              child: Text(
                '${l10n.stockBatchesTitle} - ${item.name}',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Expanded(
              child: batchesAsync.when(
                loading: () => LoadingView(message: l10n.stockBatchesTitle),
                error: (error, stack) => Center(child: Text('Error: $error')),
                data: (batches) {
                  if (batches.isEmpty) {
                    return Center(child: Text(l10n.stockBatchesEmpty));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.spacing16),
                    itemCount: batches.length,
                    itemBuilder: (context, index) {
                      final batch = batches[index];
                      final canVoid = !batch.isVoided && !batch.isTouched;

                      return Card(
                        color: batch.isVoided
                            ? Theme.of(context).disabledColor.withValues(alpha: 0.1)
                            : null,
                        child: ListTile(
                          title: Text(
                            '${l10n.stockBatchReceivedLabel}: ${batch.quantityReceived.toDisplayString()}',
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  '${l10n.stockBatchRemainingLabel}: ${batch.quantityRemaining.toDisplayString()}'),
                              if (batch.costPerUnit != null)
                                Text(
                                    '${l10n.stockBatchCostLabel}: ${batch.costPerUnit!.toDisplayString()}'),
                              Text(_getBatchStatusLabel(l10n, batch)),
                            ],
                          ),
                          trailing: canVoid
                              ? IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _voidBatch(context, ref, batch.id),
                                )
                              : null,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTokens.spacing16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getBatchStatusLabel(AppLocalizations l10n, batch) {
    if (batch.isVoided) return l10n.stockBatchStatusVoided;
    if (batch.isTouched) return l10n.stockBatchStatusPartiallySold;
    return l10n.stockBatchStatusUntouched;
  }

  Future<void> _voidBatch(BuildContext context, WidgetRef ref, String id) async {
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

    final result = await ref
        .read(stockScreenControllerProvider.notifier)
        .voidBatch(id, profile.businessId!);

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

// -----------------------------------------------------------------------------
// Batch history full screen (compact widths)
// -----------------------------------------------------------------------------

class _BatchHistoryFullScreen extends ConsumerWidget {
  const _BatchHistoryFullScreen({
    required this.item,
    required this.profile,
  });

  final Item item;
  final CurrentProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appL10nProvider);
    final batchesAsync = ref.watch(watchBatchesProvider((
      businessId: profile.businessId!,
      itemId: item.id,
    )));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: l10n.formCloseTooltip,
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('${l10n.stockBatchesTitle} - ${item.name}'),
      ),
      body: batchesAsync.when(
        loading: () => LoadingView(message: l10n.stockBatchesTitle),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (batches) {
          if (batches.isEmpty) {
            return Center(child: Text(l10n.stockBatchesEmpty));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppTokens.spacing16),
            itemCount: batches.length,
            itemBuilder: (context, index) {
              final batch = batches[index];
              final canVoid = !batch.isVoided && !batch.isTouched;

              return Card(
                color: batch.isVoided
                    ? Theme.of(context).disabledColor.withValues(alpha: 0.1)
                    : null,
                child: ListTile(
                  title: Text(
                    '${l10n.stockBatchReceivedLabel}: ${batch.quantityReceived.toDisplayString()}',
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '${l10n.stockBatchRemainingLabel}: ${batch.quantityRemaining.toDisplayString()}'),
                      if (batch.costPerUnit != null)
                        Text(
                            '${l10n.stockBatchCostLabel}: ${batch.costPerUnit!.toDisplayString()}'),
                      Text(_getBatchStatusLabel(l10n, batch)),
                    ],
                  ),
                  trailing: canVoid
                      ? IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _voidBatch(context, ref, batch.id),
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _getBatchStatusLabel(AppLocalizations l10n, batch) {
    if (batch.isVoided) return l10n.stockBatchStatusVoided;
    if (batch.isTouched) return l10n.stockBatchStatusPartiallySold;
    return l10n.stockBatchStatusUntouched;
  }

  Future<void> _voidBatch(BuildContext context, WidgetRef ref, String id) async {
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

    final result = await ref
        .read(stockScreenControllerProvider.notifier)
        .voidBatch(id, profile.businessId!);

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

final watchBatchesProvider = StreamProvider.family(
    (ref, ({String businessId, String itemId}) params) {
  return ref
      .watch(stockRepositoryProvider)
      .watchBatches(params.businessId, params.itemId);
});
