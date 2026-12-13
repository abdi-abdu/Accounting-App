import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/app_database_provider.dart';
import '../../../shared_models/money.dart';
import '../../../shared_models/quantity.dart';
import '../../items/data/item_repository.dart';
import '../domain/stock_batch.dart';
import '../domain/stock_rules.dart';

/// Result of adding a stock batch.
sealed class AddBatchResult {}

class AddBatchSuccess extends AddBatchResult {
  AddBatchSuccess(this.batch);
  final StockBatch batch;
}

class AddBatchValidationFailed extends AddBatchResult {
  AddBatchValidationFailed(this.validation);
  final StockBatchValidation validation;
}

class AddBatchItemNotFound extends AddBatchResult {}

class AddBatchItemInactive extends AddBatchResult {}

class AddBatchItemWrongBusiness extends AddBatchResult {}

/// Result of voiding a batch.
sealed class VoidBatchResult {}

class VoidBatchSuccess extends VoidBatchResult {}

class VoidBatchNotFound extends VoidBatchResult {}

class VoidBatchCannotVoid extends VoidBatchResult {
  VoidBatchCannotVoid(this.reason);
  final CanVoidResult reason;
}

/// Repository for stock batches (UC-06, Rule 1 & 2: stock is a ledger, FIFO).
/// Offline-first: writes go to Drift first, sync pushes to Supabase later.
/// Owner devices store cost; Staff devices store null cost (Convention 10).
class StockRepository {
  StockRepository({
    required AppDatabase db,
    required ItemRepository itemRepository,
    Future<void> Function(String table, Map<String, dynamic> data)? insertFn,
    Future<void> Function(String table, String id, Map<String, dynamic> data)? updateFn,
    Future<List<Map<String, dynamic>>> Function(String table, String businessId)? fetchTableFn,
    Future<List<Map<String, dynamic>>> Function(String businessId)? fetchStaffViewFn,
  })  : _db = db,
        _itemRepository = itemRepository,
        _uuid = const Uuid(),
        _insertFn = insertFn ?? _defaultInsert,
        _updateFn = updateFn ?? _defaultUpdate,
        _fetchTableFn = fetchTableFn ?? _defaultFetchTable,
        _fetchStaffViewFn = fetchStaffViewFn ?? _defaultFetchStaffView;

  final AppDatabase _db;
  final ItemRepository _itemRepository;
  final Uuid _uuid;
  
  final Future<void> Function(String table, Map<String, dynamic> data) _insertFn;
  final Future<void> Function(String table, String id, Map<String, dynamic> data) _updateFn;
  final Future<List<Map<String, dynamic>>> Function(String table, String businessId) _fetchTableFn;
  final Future<List<Map<String, dynamic>>> Function(String businessId) _fetchStaffViewFn;

  static const _tableName = 'stock_batches';
  static const _staffViewName = 'stock_batches_staff_view';
  
  // Default implementations using real Supabase
  static Future<void> _defaultInsert(String table, Map<String, dynamic> data) async {
    await Supabase.instance.client.from(table).insert(data);
  }
  
  static Future<void> _defaultUpdate(String table, String id, Map<String, dynamic> data) async {
    await Supabase.instance.client.from(table).update(data).eq('id', id);
  }
  
  static Future<List<Map<String, dynamic>>> _defaultFetchTable(String table, String businessId) async {
    final result = await Supabase.instance.client.from(table).select().eq('business_id', businessId);
    return (result as List).cast<Map<String, dynamic>>();
  }
  
  static Future<List<Map<String, dynamic>>> _defaultFetchStaffView(String businessId) async {
    final result = await Supabase.instance.client.from(_staffViewName).select().eq('business_id', businessId);
    return (result as List).cast<Map<String, dynamic>>();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LOCAL READS
  // ─────────────────────────────────────────────────────────────────────────

  /// Streams stock levels (total remaining quantity per item) for a business.
  ///
  /// Sums quantity_remaining for all non-voided batches per item.
  /// Used by the Stock screen to display current stock for each item.
  Stream<Map<String, Quantity>> watchStockLevels(String businessId) {
    return (_db.select(_db.stockBatchRows)
          ..where((tbl) =>
              tbl.businessId.equals(businessId) &
              tbl.isVoided.equals(false)))
        .watch()
        .map((rows) {
      // Group by item_id and sum remaining quantities
      final Map<String, int> totals = {};
      
      for (final row in rows) {
        totals[row.itemId] = (totals[row.itemId] ?? 0) + row.quantityRemainingMilli;
      }
      
      return totals.map((itemId, milli) => MapEntry(itemId, Quantity.fromMilli(milli)));
    });
  }

  /// Streams all batches for a specific item, newest first (Owner screens only).
  ///
  /// Used by the batch history view where Owner can see costs and void batches.
  Stream<List<StockBatch>> watchBatches(String businessId, String itemId) {
    return (_db.select(_db.stockBatchRows)
          ..where((tbl) =>
              tbl.businessId.equals(businessId) &
              tbl.itemId.equals(itemId))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.receivedAt)]))
        .watch()
        .map((rows) => rows.map(_rowToEntity).toList());
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LOCAL WRITES (offline-first)
  // ─────────────────────────────────────────────────────────────────────────

  /// Creates a new stock batch (UC-06, Owner only).
  ///
  /// Validates quantity and cost, checks the item is active and in this business,
  /// writes locally with synced=false and receivedAt = now, then pushes to Supabase.
  ///
  /// [currentUserId]: The profile ID of the user creating the batch (Owner).
  Future<AddBatchResult> addBatch({
    required String businessId,
    required String itemId,
    required Quantity quantityReceived,
    required Money costPerUnit,
    required String currentUserId,
  }) async {
    // Fetch the item to validate it exists, is active, and belongs to this business
    final item = await _itemRepository.getItemById(itemId, businessId);
    
    if (item == null) {
      return AddBatchItemNotFound();
    }
    
    if (item.businessId != businessId) {
      return AddBatchItemWrongBusiness();
    }
    
    if (!item.isActive) {
      return AddBatchItemInactive();
    }

    // Validate the batch data using domain rules
    final validation = validateStockBatch(
      quantity: quantityReceived,
      costPerUnit: costPerUnit,
      unit: item.unitOfMeasure,
    );

    if (validation is! StockBatchValid) {
      return AddBatchValidationFailed(validation);
    }

    // Create the batch
    final id = _uuid.v4();
    final now = DateTime.now();

    final companion = StockBatchRowsCompanion.insert(
      id: id,
      businessId: businessId,
      itemId: itemId,
      quantityReceivedMilli: quantityReceived.milli,
      quantityRemainingMilli: quantityReceived.milli, // Initially all remaining
      purchaseCostSantim: Value(costPerUnit.santim),
      receivedAt: now,
      createdBy: currentUserId,
      isVoided: const Value(false),
      synced: const Value(false), // Not yet pushed to Supabase
    );

    await _db.into(_db.stockBatchRows).insert(companion);

    // Queue async push (fire-and-forget — errors logged but not thrown)
    _pushBatchToSupabase(id, businessId, currentUserId);

    return AddBatchSuccess(StockBatch(
      id: id,
      businessId: businessId,
      itemId: itemId,
      quantityReceived: quantityReceived,
      quantityRemaining: quantityReceived,
      costPerUnit: costPerUnit,
      receivedAt: now,
      createdBy: currentUserId,
      isVoided: false,
      voidedAt: null,
    ));
  }

  /// Voids a stock batch (Owner only, mistake correction).
  ///
  /// Returns an error unless canVoidBatch returns CanVoid. Writes locally
  /// (isVoided = true, voidedAt = now, synced = false), then pushes to Supabase.
  ///
  /// Note: voided_by is set by the Supabase trigger, so we never send it.
  Future<VoidBatchResult> voidBatch(String id, String businessId) async {
    final row = await (_db.select(_db.stockBatchRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .getSingleOrNull();

    if (row == null) {
      return VoidBatchNotFound();
    }

    final batch = _rowToEntity(row);

    // Check domain rules
    final canVoid = canVoidBatch(batch);
    if (canVoid is! CanVoid) {
      return VoidBatchCannotVoid(canVoid);
    }

    // Mark as voided locally
    final now = DateTime.now();
    await (_db.update(_db.stockBatchRows)
          ..where((tbl) => tbl.id.equals(id)))
        .write(StockBatchRowsCompanion(
      isVoided: const Value(true),
      voidedAt: Value(now),
      synced: const Value(false),
    ));

    // Push void update to Supabase
    _pushVoidToSupabase(id);

    return VoidBatchSuccess();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // REMOTE SYNC (Supabase ⇄ Drift)
  // ─────────────────────────────────────────────────────────────────────────

  /// Pulls stock batches from Supabase and merges into local DB.
  ///
  /// Owner reads from stock_batches table (includes cost and is_voided).
  /// Staff reads from stock_batches_staff_view (excludes cost and voided batches).
  ///
  /// For Staff: after a successful fetch, any local synced row that is absent
  /// from the server response is marked as voided. This is because the staff view
  /// hides voided batches — if a batch was voided by the Owner on another device,
  /// it will disappear from the Staff view, and we need to reflect that locally.
  ///
  /// Never overwrites a local row whose synced=false (pending push).
  Future<void> pullFromServer(String businessId, {required bool isOwner}) async {
    if (kDebugMode) {
      debugPrint('[sync] stock_batches pull start (isOwner: $isOwner)');
    }

    try {
      final rows = isOwner 
          ? await _fetchTableFn(_tableName, businessId)
          : await _fetchStaffViewFn(businessId);

      if (kDebugMode) {
        debugPrint('[sync] stock_batches pulled ${rows.length} rows');
      }

      final serverIds = <String>{};

      for (final json in rows) {
        final id = json['id'] as String;
        serverIds.add(id);

        // Check if we have a local unsynced version — never overwrite it
        final local = await (_db.select(_db.stockBatchRows)
              ..where((tbl) => tbl.id.equals(id)))
            .getSingleOrNull();

        if (local != null && !local.synced) {
          if (kDebugMode) {
            debugPrint('[sync] stock_batches skip unsynced: $id');
          }
          continue;
        }

        // Upsert the server row
        final companion = _jsonToCompanion(json, isOwner: isOwner);
        await _db
            .into(_db.stockBatchRows)
            .insertOnConflictUpdate(companion.copyWith(synced: const Value(true)));
      }

      // Staff-only: mark local synced rows that are absent from server as voided.
      // The staff view hides voided batches, so if a batch is missing, it was voided.
      if (!isOwner) {
        final allLocalSynced = await (_db.select(_db.stockBatchRows)
              ..where((tbl) =>
                  tbl.businessId.equals(businessId) &
                  tbl.synced.equals(true)))
            .get();

        for (final local in allLocalSynced) {
          if (!serverIds.contains(local.id) && !local.isVoided) {
            if (kDebugMode) {
              debugPrint('[sync] stock_batches mark voided (staff): ${local.id}');
            }
            await (_db.update(_db.stockBatchRows)
                  ..where((tbl) => tbl.id.equals(local.id)))
                .write(StockBatchRowsCompanion(
              isVoided: const Value(true),
              voidedAt: Value(DateTime.now()),
            ));
          }
        }
      }

      if (kDebugMode) {
        debugPrint('[sync] stock_batches pull complete');
      }
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] stock_batches PostgrestException: '
            'code=${e.code}, message=${e.message}');
      }
      // Swallow — offline-first means local data remains usable
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] stock_batches error: ${e.runtimeType} $e');
      }
    }
  }

  /// Pushes one batch to Supabase (fire-and-forget, used after addBatch).
  Future<void> _pushBatchToSupabase(String id, String businessId, String createdBy) async {
    if (kDebugMode) {
      debugPrint('[sync] stock_batches insert attempt: $id');
    }

    try {
      final row = await (_db.select(_db.stockBatchRows)
            ..where((tbl) =>
                tbl.id.equals(id) & tbl.businessId.equals(businessId)))
          .getSingleOrNull();

      if (row == null) return; // Already deleted or not found

      final json = {
        'id': row.id,
        'business_id': row.businessId,
        'item_id': row.itemId,
        'quantity_received': Quantity.fromMilli(row.quantityReceivedMilli).toSupabaseString(),
        'quantity_remaining': Quantity.fromMilli(row.quantityRemainingMilli).toSupabaseString(),
        'purchase_cost_per_unit': row.purchaseCostSantim != null
            ? Money.fromSantim(row.purchaseCostSantim!).toSupabaseString()
            : '0.00', // Should never happen for Owner, but safety fallback
        'received_at': row.receivedAt.toUtc().toIso8601String(),
        'created_by': row.createdBy,
        'is_voided': row.isVoided,
      };

      await _insertFn(_tableName, json);

      // Mark as synced locally
      await (_db.update(_db.stockBatchRows)
            ..where((tbl) => tbl.id.equals(id)))
          .write(const StockBatchRowsCompanion(synced: Value(true)));

      if (kDebugMode) {
        debugPrint('[sync] stock_batches insert ok: $id');
      }
    } on PostgrestException catch (e) {
      // Duplicate key (23505) is success — the batch already exists on server
      if (e.code == '23505') {
        if (kDebugMode) {
          debugPrint('[sync] stock_batches duplicate key (success): $id');
        }
        await (_db.update(_db.stockBatchRows)
              ..where((tbl) => tbl.id.equals(id)))
            .write(const StockBatchRowsCompanion(synced: Value(true)));
        return;
      }

      if (kDebugMode) {
        debugPrint('[sync] stock_batches PostgrestException for $id: '
            'code=${e.code}, message=${e.message}');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] stock_batches error for $id: ${e.runtimeType} $e');
      }
    }
  }

  /// Pushes a void update to Supabase (fire-and-forget, used after voidBatch).
  Future<void> _pushVoidToSupabase(String id) async {
    if (kDebugMode) {
      debugPrint('[sync] stock_batches void attempt: $id');
    }

    try {
      final row = await (_db.select(_db.stockBatchRows)
            ..where((tbl) => tbl.id.equals(id)))
          .getSingleOrNull();

      if (row == null || !row.isVoided) return;

      // Send only is_voided and voided_at (voided_by is set by trigger)
      await _updateFn(_tableName, id, {
        'is_voided': true,
        'voided_at': row.voidedAt!.toUtc().toIso8601String(),
      });

      // Mark as synced locally
      await (_db.update(_db.stockBatchRows)
            ..where((tbl) => tbl.id.equals(id)))
          .write(const StockBatchRowsCompanion(synced: Value(true)));

      if (kDebugMode) {
        debugPrint('[sync] stock_batches void ok: $id');
      }
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] stock_batches void PostgrestException for $id: '
            'code=${e.code}, message=${e.message}');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] stock_batches void error for $id: ${e.runtimeType} $e');
      }
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CONVERTERS
  // ─────────────────────────────────────────────────────────────────────────

  StockBatch _rowToEntity(StockBatchRow row) {
    return StockBatch(
      id: row.id,
      businessId: row.businessId,
      itemId: row.itemId,
      quantityReceived: Quantity.fromMilli(row.quantityReceivedMilli),
      quantityRemaining: Quantity.fromMilli(row.quantityRemainingMilli),
      costPerUnit: row.purchaseCostSantim != null
          ? Money.fromSantim(row.purchaseCostSantim!)
          : null,
      receivedAt: row.receivedAt,
      createdBy: row.createdBy,
      isVoided: row.isVoided,
      voidedAt: row.voidedAt,
    );
  }

  StockBatchRowsCompanion _jsonToCompanion(
    Map<String, dynamic> json, {
    required bool isOwner,
  }) {
    return StockBatchRowsCompanion.insert(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      itemId: json['item_id'] as String,
      quantityReceivedMilli: Quantity.fromSupabaseNumeric(json['quantity_received']).milli,
      quantityRemainingMilli: Quantity.fromSupabaseNumeric(json['quantity_remaining']).milli,
      // Owner gets cost from table; Staff gets null (view omits this column)
      purchaseCostSantim: isOwner && json.containsKey('purchase_cost_per_unit')
          ? Value(Money.fromSupabaseNumeric(json['purchase_cost_per_unit']).santim)
          : const Value(null),
      receivedAt: DateTime.parse(json['received_at'] as String),
      createdBy: json['created_by'] as String,
      // is_voided only appears in Owner's table read; Staff view excludes voided batches
      isVoided: Value(isOwner && json.containsKey('is_voided')
          ? (json['is_voided'] as bool)
          : false),
      voidedAt: Value(isOwner && json.containsKey('voided_at') && json['voided_at'] != null
          ? DateTime.parse(json['voided_at'] as String)
          : null),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────
// PROVIDER
// ─────────────────────────────────────────────────────────────────────────

final stockRepositoryProvider = Provider<StockRepository>((ref) {
  return StockRepository(
    db: ref.watch(appDatabaseProvider),
    itemRepository: ref.watch(itemRepositoryProvider),
    // Uses default Supabase implementations
  );
});
