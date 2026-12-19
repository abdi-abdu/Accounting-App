import 'package:accountant_app/core/auth/session_state.dart';
import 'package:accountant_app/core/database/app_database.dart';
import 'package:accountant_app/core/sync/initial_sync_provider.dart';
import 'package:accountant_app/features/categories/data/category_repository.dart';
import 'package:accountant_app/features/items/data/item_repository.dart';
import 'package:accountant_app/features/stock/data/stock_repository.dart';
import 'package:accountant_app/shared_models/user_role.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late List<String> pullSequence; // Track order of pulls

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    pullSequence = [];

    container = ProviderContainer(
      overrides: [
        // Mock profile provider
        currentProfileProvider.overrideWith((ref) async {
          return const CurrentProfile(
            id: 'user-1',
            businessId: 'biz-1',
            fullName: 'Test User',
            role: UserRole.owner,
          );
        }),

        // Mock repositories with tracking
        categoryRepositoryProvider.overrideWithValue(
          _FakeCategoryRepository(pullSequence),
        ),
        itemRepositoryProvider.overrideWithValue(
          _FakeItemRepository(pullSequence),
        ),
        stockRepositoryProvider.overrideWithValue(
          _FakeStockRepository(pullSequence),
        ),
      ],
    );
  });

  tearDown(() async {
    await db.close();
    container.dispose();
  });

  test('initial sync calls categories, items, stock pulls in that order once per session', () async {
    // Listen to trigger the sync
    final listener = container.listen(
      initialSyncProvider,
      (previous, next) {},
    );

    // Wait for sync to complete
    await container.read(initialSyncProvider.future);

    // Verify sequence
    expect(pullSequence, ['categories', 'items', 'stock']);

    // Clean up
    listener.close();
  });
}

class _FakeCategoryRepository implements CategoryRepository {
  _FakeCategoryRepository(this.pullSequence);
  final List<String> pullSequence;

  @override
  Future<void> pullFromServer(String businessId) async {
    pullSequence.add('categories');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeItemRepository implements ItemRepository {
  _FakeItemRepository(this.pullSequence);
  final List<String> pullSequence;

  @override
  Future<void> pullFromServer(String businessId) async {
    pullSequence.add('items');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _FakeStockRepository implements StockRepository {
  _FakeStockRepository(this.pullSequence);
  final List<String> pullSequence;

  @override
  Future<void> pullFromServer(String businessId, {required bool isOwner}) async {
    pullSequence.add('stock');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
