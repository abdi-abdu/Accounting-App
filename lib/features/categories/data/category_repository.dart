import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/app_database_provider.dart';
import '../../../core/network/supabase_client_provider.dart';
import '../domain/category.dart';
import '../domain/category_rules.dart';

// TODO: Local Drift data is not cleared on sign-out. Reads are filtered by
// businessId so cross-tenant leakage is impossible at the app level, but
// stale rows from a previous session remain on-device. Revisit during the
// sync-hardening phase (Phase 10) — add a sign-out cleanup step or a
// business_id-scoped cache-invalidation mechanism.

class CategoryRepository {
  CategoryRepository(this._db, this._supabase);

  final AppDatabase _db;
  final SupabaseClient _supabase;

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  /// Stream of active categories for [businessId], ordered by name.
  /// Emits a new list whenever any relevant row changes in the local DB.
  Stream<List<Category>> watchCategories(String businessId) {
    return (_db.select(_db.categoryRows)
          ..where((t) =>
              t.businessId.equals(businessId) & t.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .watch()
        .map((rows) => rows.map(_toEntity).toList());
  }

  /// Stream of all categories (active + inactive) for [businessId], ordered by name.
  /// Used by UI that needs to show inactive categories (e.g. history, reports).
  Stream<List<Category>> watchAllCategories(String businessId) {
    return (_db.select(_db.categoryRows)
          ..where((tbl) => tbl.businessId.equals(businessId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .watch()
        .map((rows) => rows.map(_toEntity).toList());
  }

  /// Counts how many active items belong to [categoryId].
  ///
  /// Reads from the local items table (core/database/tables/items_table.dart)
  /// to avoid a categories→items dependency at the repository level. The count
  /// is used in the deactivate-category confirmation dialog (Module 3 §2.4).
  Future<int> countActiveItemsInCategory(String categoryId) async {
    // Direct query on the items table in core/ — no import of items feature.
    final query = _db.customSelect(
      'SELECT COUNT(*) AS cnt FROM item_rows '
      'WHERE category_id = ? AND is_active = 1',
      variables: [Variable.withString(categoryId)],
      readsFrom: {_db.itemRows},
    );

    final result = await query.getSingle();
    return result.read<int>('cnt');
  }

  /// Fetches a single category by ID (local only).
  Future<Category?> getCategoryById(String id, String businessId) async {
    final row = await (_db.select(_db.categoryRows)
          ..where((tbl) =>
              tbl.id.equals(id) & tbl.businessId.equals(businessId)))
        .getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  // ---------------------------------------------------------------------------
  // Writes
  // ---------------------------------------------------------------------------

  /// Adds a new category. Validates first; returns a [CategoryValidationResult].
  /// On [CategoryNameValid]: writes locally (synced=false), then attempts
  /// a best-effort upsert to Supabase. On any Supabase failure, swallows the
  /// error and leaves synced=false.
  Future<CategoryValidationResult> add({
    required String businessId,
    required String name,
  }) async {
    final existingNames = await _activeNamesForBusiness(businessId);
    final result = validateCategoryName(
      proposedName: name,
      existingActiveNames: existingNames,
    );
    if (result is! CategoryNameValid) return result;

    final trimmed = name.trim();
    final id = const Uuid().v4();

    await _db.into(_db.categoryRows).insert(
          CategoryRowsCompanion.insert(
            id: id,
            businessId: businessId,
            name: trimmed,
            isActive: const Value(true),
            synced: const Value(false),
          ),
        );

    await _trySyncRow(id, businessId, trimmed, true);
    return const CategoryNameValid();
  }

  /// Renames an existing category. Validates uniqueness excluding the renamed
  /// row itself. Same local-first + best-effort sync pattern as [add].
  Future<CategoryValidationResult> rename({
    required String id,
    required String businessId,
    required String newName,
  }) async {
    final existingNames = await _activeNamesForBusiness(businessId,
        excludeId: id);
    final result = validateCategoryName(
      proposedName: newName,
      existingActiveNames: existingNames,
    );
    if (result is! CategoryNameValid) return result;

    final trimmed = newName.trim();

    await (_db.update(_db.categoryRows)
          ..where((t) => t.id.equals(id)))
        .write(CategoryRowsCompanion(
          name: Value(trimmed),
          synced: const Value(false),
        ));

    await _trySyncRow(id, businessId, trimmed, true);
    return const CategoryNameValid();
  }

  /// Soft-deletes a category (sets is_active=false). Never hard-deletes — all
  /// historical item references remain valid (Module 4 Principle 4).
  Future<void> deactivate({
    required String id,
    required String businessId,
  }) async {
    await (_db.update(_db.categoryRows)
          ..where((t) => t.id.equals(id)))
        .write(const CategoryRowsCompanion(
          isActive: Value(false),
          synced: Value(false),
        ));

    await _trySyncRow(id, businessId, null, false);
  }

  /// Reactivates a deactivated category (sets is_active=true).
  /// Validates first: the name must not duplicate any ACTIVE category
  /// (case-insensitive). Returns a [CategoryValidationResult].
  /// On [CategoryNameValid]: writes locally (synced=false), then attempts
  /// a best-effort upsert to Supabase. On any Supabase failure, swallows the
  /// error and leaves synced=false.
  Future<CategoryValidationResult> reactivate({
    required String id,
    required String businessId,
  }) async {
    // Get the category to reactivate
    final category = await (_db.select(_db.categoryRows)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();

    if (category == null) {
      return const CategoryNameEmpty(); // Category not found
    }

    // Validate: name must not conflict with existing ACTIVE categories
    final existingNames = await _activeNamesForBusiness(businessId,
        excludeId: id);
    final result = validateCategoryName(
      proposedName: category.name,
      existingActiveNames: existingNames,
    );
    if (result is! CategoryNameValid) return result;

    // Local-first: reactivate
    await (_db.update(_db.categoryRows)
          ..where((t) => t.id.equals(id)))
        .write(const CategoryRowsCompanion(
          isActive: Value(true),
          synced: Value(false),
        ));

    // Best-effort sync
    await _trySyncRow(id, businessId, category.name, true);
    return const CategoryNameValid();
  }

  // ---------------------------------------------------------------------------
  // Server pull
  // ---------------------------------------------------------------------------

  /// Best-effort fetch of all categories for [businessId] from Supabase,
  /// upserted into the local DB. Never overwrites a row whose synced=false
  /// (local change wins — last-write-wins is acceptable for now per scope).
  Future<void> pullFromServer(String businessId) async {
    if (kDebugMode) {
      debugPrint('[sync] categories pull start');
    }

    try {
      final rows = await _supabase
          .from('categories')
          .select('id, business_id, name, is_active')
          .eq('business_id', businessId);

      int inserted = 0;
      int skipped = 0;

      for (final row in rows as List<dynamic>) {
        try {
          final remoteId = row['id'] as String;

          // Don't overwrite unsynced local changes.
          final local = await (_db.select(_db.categoryRows)
                ..where((t) => t.id.equals(remoteId)))
              .getSingleOrNull();

          if (local != null && !local.synced) {
            skipped++;
            if (kDebugMode) {
              debugPrint('[sync] categories skip unsynced: $remoteId');
            }
            continue;
          }

          await _db.into(_db.categoryRows).insertOnConflictUpdate(
                CategoryRowsCompanion.insert(
                  id: remoteId,
                  businessId: row['business_id'] as String,
                  name: row['name'] as String,
                  isActive: Value(row['is_active'] as bool),
                  synced: const Value(true),
                ),
              );
          inserted++;
        } catch (e) {
          if (kDebugMode) {
            final catId = row['id'] ?? 'unknown';
            debugPrint('[sync] categories error parsing row $catId: ${e.runtimeType} $e');
          }
          // Continue with other rows
        }
      }

      if (kDebugMode) {
        debugPrint('[sync] categories pulled ${(rows as List).length} rows '
            '($inserted inserted or updated, $skipped skipped because unsynced)');
      }
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] categories PostgrestException: '
            'code=${e.code}, message=${e.message}');
      }
      // Best-effort — silently ignore any network or Supabase error.
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] categories error: ${e.runtimeType} $e');
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<List<String>> _activeNamesForBusiness(
    String businessId, {
    String? excludeId,
  }) async {
    final query = _db.select(_db.categoryRows)
      ..where((t) =>
          t.businessId.equals(businessId) & t.isActive.equals(true));
    final rows = await query.get();
    return rows
        .where((r) => excludeId == null || r.id != excludeId)
        .map((r) => r.name)
        .toList();
  }

  /// Attempts to upsert a single row to Supabase. On success, marks the
  /// local row as synced=true. On any failure, swallows the error and leaves
  /// synced=false for a future sync pass.
  Future<void> _trySyncRow(
    String id,
    String businessId,
    String? name,
    bool isActive,
  ) async {
    if (kDebugMode) {
      debugPrint('[sync] categories upsert attempt: $id');
    }

    try {
      // Fetch the current name if we didn't pass it (deactivate case).
      String resolvedName = name ?? '';
      if (name == null) {
        final local = await (_db.select(_db.categoryRows)
              ..where((t) => t.id.equals(id)))
            .getSingleOrNull();
        if (local != null) resolvedName = local.name;
      }

      await _supabase.from('categories').upsert({
        'id': id,
        'business_id': businessId,
        'name': resolvedName,
        'is_active': isActive,
      });

      await (_db.update(_db.categoryRows)..where((t) => t.id.equals(id)))
          .write(const CategoryRowsCompanion(synced: Value(true)));

      if (kDebugMode) {
        debugPrint('[sync] categories upsert ok: $id');
      }
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] categories PostgrestException for $id: '
            'code=${e.code}, message=${e.message}, '
            'details=${e.details}, hint=${e.hint}');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[sync] categories error for $id: ${e.runtimeType} $e');
      }
    }
  }

  Category _toEntity(CategoryRow row) => Category(
        id: row.id,
        businessId: row.businessId,
        name: row.name,
        isActive: row.isActive,
      );
}

/// Repository provider — lives next to the repository per Convention 5.
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(supabaseClientProvider),
  );
});
