import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../../../shared_models/money.dart';
import '../../../../shared_models/quantity.dart';
import '../../../../shared_models/user_role.dart';
import '../../data/stock_repository.dart';

/// Controller for the stock screen (UC-06).
class StockScreenController extends StateNotifier<AsyncValue<void>> {
  StockScreenController({
    required this.repository,
    required this.ref,
  }) : super(const AsyncValue.data(null));

  final StockRepository repository;
  final Ref ref;

  /// Pulls stock batches from Supabase.
  /// Owner pulls from stock_batches table (with cost).
  /// Staff pulls from stock_batches_staff_view (without cost).
  Future<void> pullFromServer() async {
    final profile = ref.read(currentProfileProvider).valueOrNull;
    if (profile == null || profile.businessId == null) return;

    state = const AsyncValue.loading();
    
    try {
      await repository.pullFromServer(
        profile.businessId!,
        isOwner: profile.role == UserRole.owner,
      );
      state = const AsyncValue.data(null);
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  /// Adds a stock batch (Owner only).
  Future<AddBatchResult> addBatch({
    required String businessId,
    required String itemId,
    required Quantity quantityReceived,
    required Money costPerUnit,
    required String currentUserId,
  }) async {
    return repository.addBatch(
      businessId: businessId,
      itemId: itemId,
      quantityReceived: quantityReceived,
      costPerUnit: costPerUnit,
      currentUserId: currentUserId,
    );
  }

  /// Voids a stock batch (Owner only).
  Future<VoidBatchResult> voidBatch(String id, String businessId) async {
    return repository.voidBatch(id, businessId);
  }
}

final stockScreenControllerProvider =
    StateNotifierProvider<StockScreenController, AsyncValue<void>>((ref) {
  return StockScreenController(
    repository: ref.watch(stockRepositoryProvider),
    ref: ref,
  );
});
