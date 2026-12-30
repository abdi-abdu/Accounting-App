import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/app_database_provider.dart';
import '../../../core/network/supabase_client_provider.dart';
import '../../../shared_models/money.dart';
import '../../../shared_models/quantity.dart';
import '../domain/item.dart';
import '../domain/item_rules.dart';

/// Repository for inventory items (UC-05). Offline-first: every write goes to
/// the local Drift DB first, then queues a sync. Supabase acts as the source
/// of truth when online — full refresh on startup, real-time updates after.
class ItemRepository {
  ItemRepository({
    required AppDatabase db,
    required SupabaseClient supabase,
    List<Map<String, dynamic>> Function(String businessId)? fetchFn,
    Future<void> Function(String id, String businessId, Map<String, dynamic> data)? updateImagePathFn,
  })  : _db = db,
        _supabase = supabase,
        _uuid = const Uuid(),
        _fetchFn = fetchFn,
        _updateImagePathFn = updateImagePathFn;

  final AppDatabase _db;
  final SupabaseClient _supabase;
  final Uuid _uuid;
  final List<Map<String, dynamic>> Function(String businessId)? _fetchFn;
  final Future<void> Function(String id, String businessId, Map<String, dynamic> data)? _updateImagePathFn;

  static const _tableName = 'items';

  // ─────────────────────────────────────────────────────────────────────────
  // LOCAL READS
  // ─────────────────────────────────────────────────────────────────────────

  /// Streams all active items for the current business.
  Stream<List<Item>> watchItems(String businessId) {
    return (_db.select(_db.itemRows)
          ..where((tbl) =>
              tbl.businessId.equals(businessId) & tbl.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .watch()
        .map((rows) => rows.map(_rowToEntity).toList());
  }

  /// Streams all items (active and inactive) for the current business.
  Stream<List<Item>> watchAllItems(String businessId) {
    return (_db.select(_db.itemRows)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .watch()
        .map((rows) => rows.map(_rowToEntity).toList());
  }

  /// Streams all active items in a specific category.
  Stream<List<Item>> watchItemsByCategory(String businessId, String categoryId) {
    return (_db.select(_db.itemRows)
          ..where((tbl) =>
              tbl.businessId.equals(businessId) &
              tbl.categoryId.equals(categoryId) &
              tbl.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .watch()
        .map((rows) => rows.map(_rowToEntity).toList());
  }

  /// Fetches a single item by ID (local only).
  Future<Item?> getItemById(String id, String businessId) async {
    final row = await (_db.select(_db.itemRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .getSingleOrNull();
    return row == null ? null : _rowToEntity(row);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // LOCAL WRITES (offline-first)
  // ─────────────────────────────────────────────────────────────────────────

  /// Creates a new item (UC-05.1). Writes to local DB first, marks as unsynced,
  /// returns immediately. Background sync pushes to Supabase later.
  Future<Item> createItem({
    required String businessId,
    required String categoryId,
    required String name,
    required String unitOfMeasure,
    required Money sellingPrice,
    required Quantity reorderThreshold,
  }) async {
    final id = _uuid.v4();

    final companion = ItemRowsCompanion.insert(
      id: id,
      businessId: businessId,
      categoryId: categoryId,
      name: name,
      unitOfMeasure: unitOfMeasure,
      sellingPriceSantim: sellingPrice.santim,
      reorderThresholdMilli: Value(reorderThreshold.milli),
      isActive: const Value(true),
      synced: const Value(false), // Not yet pushed to Supabase.
    );

    await _db.into(_db.itemRows).insert(companion);

    // Queue async push (fire-and-forget — errors logged but not thrown).
    _pushToSupabase(id, businessId);

    return Item(
      id: id,
      businessId: businessId,
      categoryId: categoryId,
      name: name,
      unitOfMeasure: unitOfMeasure,
      sellingPrice: sellingPrice,
      reorderThreshold: reorderThreshold,
      barcode: null,
      imageUrl: null,
      imagePath: null,
      isActive: true,
    );
  }

  /// Updates an existing item (UC-05.2). Same offline-first pattern.
  Future<void> updateItem({
    required String id,
    required String businessId,
    required String categoryId,
    required String name,
    required String unitOfMeasure,
    required Money sellingPrice,
    required Quantity reorderThreshold,
  }) async {
    final companion = ItemRowsCompanion(
      categoryId: Value(categoryId),
      name: Value(name),
      unitOfMeasure: Value(unitOfMeasure),
      sellingPriceSantim: Value(sellingPrice.santim),
      reorderThresholdMilli: Value(reorderThreshold.milli),
      synced: const Value(false), // Mark dirty after any edit.
    );

    await (_db.update(_db.itemRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .write(companion);

    _pushToSupabase(id, businessId);
  }

  /// Soft-deletes (deactivates) an item (UC-05.3).
  Future<void> deactivateItem(String id, String businessId) async {
    await (_db.update(_db.itemRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .write(const ItemRowsCompanion(
      isActive: Value(false),
      synced: Value(false),
    ));

    _pushToSupabase(id, businessId);
  }

  /// Reactivates an item. Validates that the name does not duplicate another
  /// active item (case-insensitive) before reactivating.
  /// Returns ItemNameValidationResult — only ItemNameValid allows reactivation.
  Future<ItemNameValidationResult> reactivateItem(String id, String businessId) async {
    // Get the item being reactivated
    final item = await getItemById(id, businessId);
    if (item == null) {
      return const ItemNameEmpty(); // Item not found
    }

    // Get all active items (excluding the one being reactivated)
    final activeItems = await (_db.select(_db.itemRows)
          ..where((tbl) =>
              tbl.businessId.equals(businessId) &
              tbl.isActive.equals(true) &
              tbl.id.isNotValue(id)))
        .get();

    final activeNames = activeItems.map((row) => row.name).toList();

    // Validate the name against existing active items
    final validation = validateItemName(
      proposedName: item.name,
      existingActiveNames: activeNames,
    );

    if (validation is! ItemNameValid) {
      return validation;
    }

    // Reactivate
    await (_db.update(_db.itemRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .write(const ItemRowsCompanion(
      isActive: Value(true),
      synced: Value(false),
    ));

    _pushToSupabase(id, businessId);
    return const ItemNameValid();
  }

  /// Update the image_path for an item after a photo upload.
  /// Called by the photo upload flow after successful Storage upload.
  /// Uses fire-and-forget sync. For confirmed updates, use setItemPhotoWithConfirmation().
  Future<void> updateImagePath({
    required String id,
    required String businessId,
    required String? imagePath,
  }) async {
    await (_db.update(_db.itemRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .write(ItemRowsCompanion(
      imagePath: Value(imagePath),
      synced: const Value(false), // Mark dirty after photo change.
    ));

    _pushToSupabase(id, businessId);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // PHOTO COORDINATION (Phase 2)
  // ─────────────────────────────────────────────────────────────────────────

  /// Check if an item is eligible for photo operations.
  /// Returns null if eligible, or an error message if not.
  ///
  /// Eligibility requirements:
  /// - Item exists
  /// - Item has no pending changes (synced=true)
  Future<String?> checkItemPhotoEligibility({
    required String id,
    required String businessId,
  }) async {
    final row = await (_db.select(_db.itemRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .getSingleOrNull();

    if (row == null) {
      return 'Item not found';
    }

    if (!row.synced) {
      return 'Item has pending changes. Please wait for synchronization to complete.';
    }

    return null; // Eligible
  }

  /// Set item photo with confirmed Supabase database update.
  /// Returns the previous photo path if one exists (for cleanup).
  /// Throws on database update failure or if item has pending changes.
  Future<String?> setItemPhotoWithConfirmation({
    required String id,
    required String businessId,
    required String newPhotoPath,
  }) async {
    if (kDebugMode) {
      debugPrint('[items] setItemPhoto: $id → $newPhotoPath');
    }

    // Read current item state and verify it's synced
    final row = await (_db.select(_db.itemRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .getSingleOrNull();

    if (row == null) {
      throw Exception('Item not found: $id');
    }

    // CORRECTION 1: Reject operation if item has pending changes
    if (!row.synced) {
      throw Exception(
        'Cannot update photo: item has pending changes. '
        'Please wait for synchronization to complete.',
      );
    }

    // Capture snapshot of all synchronized fields for atomic verification
    final snapshot = _ItemSnapshot(
      categoryId: row.categoryId,
      name: row.name,
      unitOfMeasure: row.unitOfMeasure,
      sellingPriceSantim: row.sellingPriceSantim,
      reorderThresholdMilli: row.reorderThresholdMilli,
      isActive: row.isActive,
      imagePath: row.imagePath,
    );

    final previousPhotoPath = row.imagePath;

    // Update local database
    await (_db.update(_db.itemRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .write(ItemRowsCompanion(
      imagePath: Value(newPhotoPath),
      synced: const Value(false),
    ));

    // Confirm remote update (synchronous, not fire-and-forget)
    try {
      if (_updateImagePathFn != null) {
        await _updateImagePathFn(id, businessId, {'image_path': newPhotoPath});
      } else {
        await _supabase.from(_tableName).update({
          'image_path': newPhotoPath,
        }).eq('id', id).eq('business_id', businessId);
      }

      // CORRECTION 2: Atomic conditional sync verification
      // Mark synced=true only if all synchronized fields match the snapshot
      final updatedCount = await (_db.update(_db.itemRows)
            ..where((tbl) =>
                tbl.id.equals(id) &
                tbl.businessId.equals(businessId) &
                tbl.categoryId.equals(snapshot.categoryId) &
                tbl.name.equals(snapshot.name) &
                tbl.unitOfMeasure.equals(snapshot.unitOfMeasure) &
                tbl.sellingPriceSantim.equals(snapshot.sellingPriceSantim) &
                tbl.reorderThresholdMilli.equals(snapshot.reorderThresholdMilli) &
                tbl.isActive.equals(snapshot.isActive) &
                tbl.imagePath.equals(newPhotoPath))) // Verify our write succeeded
          .write(const ItemRowsCompanion(synced: Value(true)));

      if (kDebugMode) {
        if (updatedCount > 0) {
          debugPrint('[items] setItemPhoto confirmed and synced: $id');
        } else {
          debugPrint('[items] setItemPhoto confirmed but row changed (left dirty): $id');
        }
      }

      return previousPhotoPath;
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        debugPrint('[items] setItemPhoto PostgrestException: ${e.message}');
      }
      // CORRECTION: Safe restoration — only restore if complete snapshot still matches
      // This prevents marking unrelated concurrent edits as synchronized
      await (_db.update(_db.itemRows)
            ..where((tbl) =>
                tbl.id.equals(id) &
                tbl.businessId.equals(businessId) &
                tbl.categoryId.equals(snapshot.categoryId) &
                tbl.name.equals(snapshot.name) &
                tbl.unitOfMeasure.equals(snapshot.unitOfMeasure) &
                tbl.sellingPriceSantim.equals(snapshot.sellingPriceSantim) &
                tbl.reorderThresholdMilli.equals(snapshot.reorderThresholdMilli) &
                tbl.isActive.equals(snapshot.isActive) &
                tbl.imagePath.equals(newPhotoPath))) // Only if our write is current
          .write(ItemRowsCompanion(
        imagePath: Value(previousPhotoPath),
        synced: Value(snapshot.wasInitiallySynced),
      ));
      throw Exception('Database update failed: ${e.message}');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[items] setItemPhoto error: ${e.runtimeType} $e');
      }
      // CORRECTION: Safe restoration — only restore if complete snapshot still matches
      await (_db.update(_db.itemRows)
            ..where((tbl) =>
                tbl.id.equals(id) &
                tbl.businessId.equals(businessId) &
                tbl.categoryId.equals(snapshot.categoryId) &
                tbl.name.equals(snapshot.name) &
                tbl.unitOfMeasure.equals(snapshot.unitOfMeasure) &
                tbl.sellingPriceSantim.equals(snapshot.sellingPriceSantim) &
                tbl.reorderThresholdMilli.equals(snapshot.reorderThresholdMilli) &
                tbl.isActive.equals(snapshot.isActive) &
                tbl.imagePath.equals(newPhotoPath)))
          .write(ItemRowsCompanion(
        imagePath: Value(previousPhotoPath),
        synced: Value(snapshot.wasInitiallySynced),
      ));
      throw Exception('Database update failed: $e');
    }
  }

  /// Remove item photo with confirmed Supabase database update.
  /// Returns the previous photo path if one exists (for cleanup).
  /// Throws on database update failure or if item has pending changes.
  Future<String?> removeItemPhotoWithConfirmation({
    required String id,
    required String businessId,
  }) async {
    if (kDebugMode) {
      debugPrint('[items] removeItemPhoto: $id');
    }

    // Read current item state and verify it's synced
    final row = await (_db.select(_db.itemRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .getSingleOrNull();

    if (row == null) {
      throw Exception('Item not found: $id');
    }

    // CORRECTION 1: Reject operation if item has pending changes
    if (!row.synced) {
      throw Exception(
        'Cannot remove photo: item has pending changes. '
        'Please wait for synchronization to complete.',
      );
    }

    final previousPhotoPath = row.imagePath;

    if (previousPhotoPath == null) {
      if (kDebugMode) {
        debugPrint('[items] removeItemPhoto: no photo to remove');
      }
      return null; // Nothing to remove
    }

    // Capture snapshot of all synchronized fields for atomic verification
    final snapshot = _ItemSnapshot(
      categoryId: row.categoryId,
      name: row.name,
      unitOfMeasure: row.unitOfMeasure,
      sellingPriceSantim: row.sellingPriceSantim,
      reorderThresholdMilli: row.reorderThresholdMilli,
      isActive: row.isActive,
      imagePath: row.imagePath,
    );

    // Update local database
    await (_db.update(_db.itemRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .write(const ItemRowsCompanion(
      imagePath: Value(null),
      synced: Value(false),
    ));

    // Confirm remote update (synchronous, not fire-and-forget)
    try {
      if (_updateImagePathFn != null) {
        await _updateImagePathFn(id, businessId, {'image_path': null});
      } else {
        await _supabase.from(_tableName).update({
          'image_path': null,
        }).eq('id', id).eq('business_id', businessId);
      }

      // CORRECTION 2: Atomic conditional sync verification
      // Mark synced=true only if all synchronized fields match the snapshot
      final updatedCount = await (_db.update(_db.itemRows)
            ..where((tbl) =>
                tbl.id.equals(id) &
                tbl.businessId.equals(businessId) &
                tbl.categoryId.equals(snapshot.categoryId) &
                tbl.name.equals(snapshot.name) &
                tbl.unitOfMeasure.equals(snapshot.unitOfMeasure) &
                tbl.sellingPriceSantim.equals(snapshot.sellingPriceSantim) &
                tbl.reorderThresholdMilli.equals(snapshot.reorderThresholdMilli) &
                tbl.isActive.equals(snapshot.isActive) &
                tbl.imagePath.equalsNullable(null))) // Verify our write succeeded
          .write(const ItemRowsCompanion(synced: Value(true)));

      if (kDebugMode) {
        if (updatedCount > 0) {
          debugPrint('[items] removeItemPhoto confirmed and synced: $id');
        } else {
          debugPrint('[items] removeItemPhoto confirmed but row changed (left dirty): $id');
        }
      }

      return previousPhotoPath;
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        debugPrint('[items] removeItemPhoto PostgrestException: ${e.message}');
      }
      // CORRECTION: Safe restoration — only restore if complete snapshot still matches
      await (_db.update(_db.itemRows)
            ..where((tbl) =>
                tbl.id.equals(id) &
                tbl.businessId.equals(businessId) &
                tbl.categoryId.equals(snapshot.categoryId) &
                tbl.name.equals(snapshot.name) &
                tbl.unitOfMeasure.equals(snapshot.unitOfMeasure) &
                tbl.sellingPriceSantim.equals(snapshot.sellingPriceSantim) &
                tbl.reorderThresholdMilli.equals(snapshot.reorderThresholdMilli) &
                tbl.isActive.equals(snapshot.isActive) &
                tbl.imagePath.equalsNullable(null))) // Only if our write is current
          .write(ItemRowsCompanion(
        imagePath: Value(previousPhotoPath),
        synced: Value(snapshot.wasInitiallySynced),
      ));
      throw Exception('Database update failed: ${e.message}');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[items] removeItemPhoto error: ${e.runtimeType} $e');
      }
      // CORRECTION: Safe restoration — only restore if complete snapshot still matches
      await (_db.update(_db.itemRows)
            ..where((tbl) =>
                tbl.id.equals(id) &
                tbl.businessId.equals(businessId) &
                tbl.categoryId.equals(snapshot.categoryId) &
                tbl.name.equals(snapshot.name) &
                tbl.unitOfMeasure.equals(snapshot.unitOfMeasure) &
                tbl.sellingPriceSantim.equals(snapshot.sellingPriceSantim) &
                tbl.reorderThresholdMilli.equals(snapshot.reorderThresholdMilli) &
                tbl.isActive.equals(snapshot.isActive) &
                tbl.imagePath.equalsNullable(null)))
          .write(ItemRowsCompanion(
        imagePath: Value(previousPhotoPath),
        synced: Value(snapshot.wasInitiallySynced),
      ));
      throw Exception('Database update failed: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // REMOTE SYNC (Supabase ⇄ Drift)
  // ─────────────────────────────────────────────────────────────────────────

  /// Pulls all items from Supabase and merges into local DB (upsert).
  /// Called at startup and when needed to refresh from the server.
  /// Never overwrites a local row whose synced=false (pending push).
  Future<void> pullFromServer(String businessId) async {
    if (kDebugMode) {
      debugPrint('[sync] items pull start');
    }

    try {
      final rows = _fetchFn != null
          ? _fetchFn(businessId)
          : await _supabase
              .from(_tableName)
              .select()
              .eq('business_id', businessId) as List<dynamic>;

      int inserted = 0;
      int skipped = 0;

      for (final json in rows) {
        try {
          final remoteId = json['id'] as String;

          // Check if we have a local unsynced version — never overwrite it
          final local = await (_db.select(_db.itemRows)
                ..where((tbl) => tbl.id.equals(remoteId)))
              .getSingleOrNull();

          if (local != null && !local.synced) {
            skipped++;
            if (kDebugMode) {
              debugPrint('[sync] items skip unsynced: $remoteId');
            }
            continue;
          }

          final companion = _jsonToCompanion(json);
          await _db
              .into(_db.itemRows)
              .insertOnConflictUpdate(companion.copyWith(synced: const Value(true)));
          inserted++;
        } catch (e) {
          if (kDebugMode) {
            final itemId = json['id'] ?? 'unknown';
            debugPrint('[sync] items error parsing row $itemId: ${e.runtimeType} $e');
          }
          // Continue with other rows
        }
      }

      if (kDebugMode) {
        debugPrint('[sync] items pulled ${rows.length} rows '
            '($inserted inserted or updated, $skipped skipped because unsynced)');
      }
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] items PostgrestException: '
            'code=${e.code}, message=${e.message}');
      }
      // Swallow — offline-first means local data remains usable
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] items error: ${e.runtimeType} $e');
      }
    }
  }

  /// Pushes one local item to Supabase (fire-and-forget).
  Future<void> _pushToSupabase(String id, String businessId) async {
    if (kDebugMode) {
      debugPrint('[sync] items upsert attempt: $id');
    }

    try {
      final row = await (_db.select(_db.itemRows)
            ..where((tbl) =>
                tbl.id.equals(id) & tbl.businessId.equals(businessId)))
          .getSingleOrNull();

      if (row == null) return; // Already deleted or not found.

      final json = {
        'id': row.id,
        'business_id': row.businessId,
        'category_id': row.categoryId,
        'name': row.name,
        'unit_of_measure': row.unitOfMeasure,
        'master_selling_price': Money.fromSantim(row.sellingPriceSantim).toSupabaseString(),
        'reorder_threshold': Quantity.fromMilli(row.reorderThresholdMilli).toSupabaseString(),
        'is_active': row.isActive,
        'image_path': row.imagePath, // Always include, even when null (required to clear Supabase column)
      };

      await _supabase.from(_tableName).upsert(json);

      // Atomically mark synced=true only if the row still matches the uploaded snapshot.
      // This UPDATE compares all synchronized fields in the WHERE clause.
      // If any field changed during the network request, the WHERE fails and no row is updated.
      final updatedCount = await (_db.update(_db.itemRows)
            ..where((tbl) =>
                tbl.id.equals(id) &
                tbl.businessId.equals(businessId) &
                tbl.categoryId.equals(row.categoryId) &
                tbl.name.equals(row.name) &
                tbl.unitOfMeasure.equals(row.unitOfMeasure) &
                tbl.sellingPriceSantim.equals(row.sellingPriceSantim) &
                tbl.reorderThresholdMilli.equals(row.reorderThresholdMilli) &
                tbl.isActive.equals(row.isActive) &
                tbl.imagePath.equalsNullable(row.imagePath)))
          .write(const ItemRowsCompanion(synced: Value(true)));

      if (kDebugMode) {
        if (updatedCount > 0) {
          debugPrint('[sync] items upsert ok: $id');
        } else {
          debugPrint('[sync] items upsert ok but row changed during sync: $id (left dirty)');
        }
      }
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] items PostgrestException for $id: '
            'code=${e.code}, message=${e.message}, '
            'details=${e.details}, hint=${e.hint}');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] items error for $id: ${e.runtimeType} $e');
      }
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CONVERTERS
  // ─────────────────────────────────────────────────────────────────────────

  Item _rowToEntity(ItemRow row) {
    return Item(
      id: row.id,
      businessId: row.businessId,
      categoryId: row.categoryId,
      name: row.name,
      unitOfMeasure: row.unitOfMeasure,
      sellingPrice: Money.fromSantim(row.sellingPriceSantim),
      reorderThreshold: Quantity.fromMilli(row.reorderThresholdMilli),
      barcode: row.barcode,
      imageUrl: row.imageUrl,
      imagePath: row.imagePath,
      isActive: row.isActive,
    );
  }

  ItemRowsCompanion _jsonToCompanion(Map<String, dynamic> json) {
    return ItemRowsCompanion.insert(
      id: json['id'] as String,
      businessId: json['business_id'] as String,
      categoryId: json['category_id'] as String,
      name: json['name'] as String,
      unitOfMeasure: json['unit_of_measure'] as String,
      sellingPriceSantim: Money.fromSupabaseNumeric(json['master_selling_price']).santim,
      reorderThresholdMilli: Value(Quantity.fromSupabaseNumeric(json['reorder_threshold']).milli),
      barcode: Value(json['barcode'] as String?),
      imageUrl: Value(json['image_url'] as String?),
      imagePath: Value(json['image_path'] as String?),
      isActive: Value(json['is_active'] as bool? ?? true),
      synced: const Value(true), // Came from Supabase, so it's synced.
    );
  }
}

/// Snapshot of item synchronized fields for atomic verification.
class _ItemSnapshot {
  _ItemSnapshot({
    required this.categoryId,
    required this.name,
    required this.unitOfMeasure,
    required this.sellingPriceSantim,
    required this.reorderThresholdMilli,
    required this.isActive,
    required this.imagePath,
  });

  final String categoryId;
  final String name;
  final String unitOfMeasure;
  final int sellingPriceSantim;
  final int reorderThresholdMilli;
  final bool isActive;
  final String? imagePath;

  /// All items are initially synced when photo operations are allowed.
  bool get wasInitiallySynced => true;
}

final itemRepositoryProvider = Provider<ItemRepository>((ref) {
  return ItemRepository(
    db: ref.watch(appDatabaseProvider),
    supabase: ref.watch(supabaseClientProvider),
  );
});
