import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/auth/session_state.dart';
import '../../data/category_repository.dart';
import '../../domain/category.dart';

/// Watches the active categories for the current user's business.
/// Returns an empty list while the profile is loading or if businessId is null.
final categoriesStreamProvider = StreamProvider<List<Category>>((ref) {
  final profileAsync = ref.watch(currentProfileProvider);
  final businessId = profileAsync.valueOrNull?.businessId;
  if (businessId == null) return const Stream.empty();
  return ref.watch(categoryRepositoryProvider).watchCategories(businessId);
});

/// Triggers a server pull on provider creation (i.e. when the screen opens).
/// This is a FutureProvider so it runs once; the screen watches it to show a
/// loading indicator on first open.
final categoryPullProvider = FutureProvider<void>((ref) async {
  final profileAsync = ref.watch(currentProfileProvider);
  final businessId = profileAsync.valueOrNull?.businessId;
  if (businessId == null) return;
  await ref.read(categoryRepositoryProvider).pullFromServer(businessId);
});
