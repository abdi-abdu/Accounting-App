import '../../domain/item.dart';

/// View model that pairs an item with its category name for display.
/// Used by the items list screen to avoid lookup cost in the build method.
class ItemWithCategory {
  const ItemWithCategory({
    required this.item,
    required this.categoryName,
  });

  final Item item;
  final String categoryName;
}
