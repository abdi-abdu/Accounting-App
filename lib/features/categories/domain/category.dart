/// Plain Dart entity for an item category (UC-04, Module 4 §2.6).
///
/// This class is storage-agnostic — no Drift, no Supabase imports.
/// It mirrors the `categories` table columns that are meaningful to the
/// domain (id, businessId, name, isActive). The `synced` flag is an
/// infrastructure concern that lives only in the Drift table and repository.
class Category {
  const Category({
    required this.id,
    required this.businessId,
    required this.name,
    required this.isActive,
  });

  final String id;
  final String businessId;
  final String name;
  final bool isActive;

  Category copyWith({
    String? id,
    String? businessId,
    String? name,
    bool? isActive,
  }) {
    return Category(
      id: id ?? this.id,
      businessId: businessId ?? this.businessId,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          businessId == other.businessId &&
          name == other.name &&
          isActive == other.isActive;

  @override
  int get hashCode => Object.hash(id, businessId, name, isActive);

  @override
  String toString() =>
      'Category(id: $id, businessId: $businessId, name: $name, isActive: $isActive)';
}
