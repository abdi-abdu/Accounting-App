import '../../../shared_models/money.dart';
import '../../../shared_models/quantity.dart';

/// Plain entity for an inventory item (UC-05).
///
/// No Drift dependencies — pure domain data. Repositories convert between
/// ItemRow (Drift) and Item (domain). UI code always works with Item.
class Item {
  const Item({
    required this.id,
    required this.businessId,
    required this.categoryId,
    required this.name,
    required this.unitOfMeasure,
    required this.sellingPrice,
    required this.reorderThreshold,
    this.barcode,
    this.imageUrl,
    this.imagePath,
    required this.isActive,
  });

  final String id;
  final String businessId;
  final String categoryId;
  final String name;
  final String unitOfMeasure;
  final Money sellingPrice;
  final Quantity reorderThreshold;
  final String? barcode;

  /// Legacy field. Reserved, not exposed in UC-05 UI.
  final String? imageUrl;

  /// Supabase Storage object path for the item's photo.
  /// Format: business_id/item_id/photo_<unique-id>.jpg
  /// Null if no photo uploaded. Signed URLs are generated on-demand, never stored.
  final String? imagePath;

  final bool isActive;

  Item copyWith({
    String? id,
    String? businessId,
    String? categoryId,
    String? name,
    String? unitOfMeasure,
    Money? sellingPrice,
    Quantity? reorderThreshold,
    String? barcode,
    String? imageUrl,
    String? imagePath,
    bool? isActive,
  }) {
    return Item(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      unitOfMeasure: unitOfMeasure ?? this.unitOfMeasure,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      reorderThreshold: reorderThreshold ?? this.reorderThreshold,
      barcode: barcode ?? this.barcode,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePath: imagePath ?? this.imagePath,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Item &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          businessId == other.businessId &&
          categoryId == other.categoryId &&
          name == other.name &&
          unitOfMeasure == other.unitOfMeasure &&
          sellingPrice == other.sellingPrice &&
          reorderThreshold == other.reorderThreshold &&
          barcode == other.barcode &&
          imageUrl == other.imageUrl &&
          imagePath == other.imagePath &&
          isActive == other.isActive;

  @override
  int get hashCode => Object.hash(
        id,
        businessId,
        categoryId,
        name,
        unitOfMeasure,
        sellingPrice,
        reorderThreshold,
        barcode,
        imageUrl,
        imagePath,
        isActive,
      );

  @override
  String toString() {
    return 'Item(id: $id, name: $name, categoryId: $categoryId, '
        'unitOfMeasure: $unitOfMeasure, sellingPrice: $sellingPrice, '
        'reorderThreshold: $reorderThreshold, isActive: $isActive)';
  }
}
