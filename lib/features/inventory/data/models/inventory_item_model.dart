import '../../domain/entities/inventory_item.dart';
import '../../../../core/database/app_database.dart'; // Drift generated class

class InventoryItemModel extends InventoryItemEntity {
  const InventoryItemModel({
    required super.id,
    required super.name,
    super.partNumber,
    required super.quantity,
    required super.minQuantity,
    required super.purchasePrice,
    required super.sellingPrice,
    super.notes,
    required super.createdAt,
  });

  factory InventoryItemModel.fromDb(InventoryData row) {
    return InventoryItemModel(
      id: row.id,
      name: row.name,
      partNumber: row.partNumber,
      quantity: row.quantity,
      minQuantity: row.minQuantity,
      purchasePrice: row.purchasePrice,
      sellingPrice: row.sellingPrice,
      notes: row.notes,
      createdAt: row.createdAt,
    );
  }
}
