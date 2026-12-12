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
  final String? imageUrl;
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
        isActive,
      );

  @override
  String toString() {
    return 'Item(id: $id, name: $name, categoryId: $categoryId, '
        'unitOfMeasure: $unitOfMeasure, sellingPrice: $sellingPrice, '
        'reorderThreshold: $reorderThreshold, isActive: $isActive)';
  }
}
