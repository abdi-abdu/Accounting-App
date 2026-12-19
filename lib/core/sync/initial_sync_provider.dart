import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/session_state.dart';
import '../../features/categories/data/category_repository.dart';
import '../../features/items/data/item_repository.dart';
import '../../features/stock/data/stock_repository.dart';
import '../../shared_models/user_role.dart';

/// Initial sync that runs once per signed-in session as soon as the profile
/// with a businessId resolves. Pulls categories, then items, then stock (owner
/// or staff variant), sequentially. Each pull is best-effort and logged.
/// Never blocks the UI. Runs again after signing in as a different user.
class InitialSyncNotifier extends AsyncNotifier<void> {
  String? _lastSyncedBusinessId;
  UserRole? _lastSyncedRole;

  @override
  Future<void> build() async {
    final profile = ref.watch(currentProfileProvider).valueOrNull;
    
    if (profile == null || profile.businessId == null) {
      _lastSyncedBusinessId = null;
      _lastSyncedRole = null;
      return;
    }

    final businessId = profile.businessId!;
    final role = profile.role;

    // Only sync if business or role changed
    if (businessId == _lastSyncedBusinessId && role == _lastSyncedRole) {
      return;
    }

    if (kDebugMode) {
      debugPrint('[initial_sync] Starting for business=$businessId, role=$role');
    }

    _lastSyncedBusinessId = businessId;
    _lastSyncedRole = role;

    // Sequential pull: categories → items → stock
    final categoryRepo = ref.read(categoryRepositoryProvider);
    final itemRepo = ref.read(itemRepositoryProvider);
    final stockRepo = ref.read(stockRepositoryProvider);
    final isOwner = role == UserRole.owner;

    // 1. Categories
    await categoryRepo.pullFromServer(businessId);

    // 2. Items
    await itemRepo.pullFromServer(businessId);

    // 3. Stock
    await stockRepo.pullFromServer(businessId, isOwner: isOwner);

    if (kDebugMode) {
      debugPrint('[initial_sync] Complete');
    }
  }

  /// Manually trigger a re-sync (e.g., after re-authentication)
  void triggerSync() {
    ref.invalidateSelf();
  }
}

final initialSyncProvider = AsyncNotifierProvider<InitialSyncNotifier, void>(
  InitialSyncNotifier.new,
);
