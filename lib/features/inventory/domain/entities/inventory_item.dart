/// Pure Dart entity representing an inventory spare part.
///
/// Completely independent of Drift or Flutter frameworks.
class InventoryItemEntity {
  final int id;
  final String name;
  final String? partNumber;
  final int quantity;
  final int minQuantity;
  final double purchasePrice;
  final double sellingPrice;
  final String? notes;
  final DateTime createdAt;

  const InventoryItemEntity({
    required this.id,
    required this.name,
    this.partNumber,
    required this.quantity,
    required this.minQuantity,
    required this.purchasePrice,
    required this.sellingPrice,
    this.notes,
    required this.createdAt,
  });

  /// Whether this item's stock is at or below the minimum alert threshold.
  bool get isLowStock => quantity <= minQuantity;
}

/// Parameters required to create or update an inventory item.
class InventoryItemParams {
  final String name;
  final String? partNumber;
  final int quantity;
  final int minQuantity;
  final double purchasePrice;
  final double sellingPrice;
  final String? notes;

  const InventoryItemParams({
    required this.name,
    this.partNumber,
    required this.quantity,
    required this.minQuantity,
    required this.purchasePrice,
    required this.sellingPrice,
    this.notes,
  });
}
