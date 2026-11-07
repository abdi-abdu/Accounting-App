import 'package:drift/drift.dart';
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
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch()
        .map((rows) => rows.map(_toEntity).toList());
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

  // ---------------------------------------------------------------------------
  // Server pull
  // ---------------------------------------------------------------------------

  /// Best-effort fetch of all categories for [businessId] from Supabase,
  /// upserted into the local DB. Never overwrites a row whose synced=false
  /// (local change wins — last-write-wins is acceptable for now per scope).
  Future<void> pullFromServer(String businessId) async {
    try {
      final rows = await _supabase
          .from('categories')
          .select('id, business_id, name, is_active')
          .eq('business_id', businessId);

      for (final row in rows as List<dynamic>) {
        final remoteId = row['id'] as String;

        // Don't overwrite unsynced local changes.
        final local = await (_db.select(_db.categoryRows)
              ..where((t) => t.id.equals(remoteId)))
            .getSingleOrNull();

        if (local != null && !local.synced) continue;

        await _db.into(_db.categoryRows).insertOnConflictUpdate(
              CategoryRowsCompanion.insert(
                id: remoteId,
                businessId: row['business_id'] as String,
                name: row['name'] as String,
                isActive: Value(row['is_active'] as bool),
                synced: const Value(true),
              ),
            );
      }
    } catch (_) {
      // Best-effort — silently ignore any network or Supabase error.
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
    } catch (_) {
      // Best-effort — leave synced=false.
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
