/// Pure Dart entity representing an inventory spare part.
///
/// Completely independent of Drift or Flutter frameworks.
class InventoryItemEntity {
  const InventoryItemEntity({
    required this.id,
    required this.name,
    required this.quantity,
    required this.minQuantity,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.createdAt,
    this.partNumber,
    this.barcode,
    this.notes,
  });
  final int id;
  final String name;
  final String? partNumber;
  final String? barcode;
  final int quantity;
  final int minQuantity;
  final double purchasePrice;
  final double sellingPrice;
  final String? notes;
  final DateTime createdAt;

  /// Whether this item's stock is at or below the minimum alert threshold.
  bool get isLowStock => quantity <= minQuantity;
}

/// Parameters required to create or update an inventory item.
class InventoryItemParams {
  const InventoryItemParams({
    required this.name,
    required this.quantity,
    required this.minQuantity,
    required this.purchasePrice,
    required this.sellingPrice,
    this.partNumber,
    this.barcode,
    this.notes,
  });

  final String name;
  final String? partNumber;
  final String? barcode;
  final int quantity;
  final int minQuantity;
  final double purchasePrice;
  final double sellingPrice;
  final String? notes;
}
