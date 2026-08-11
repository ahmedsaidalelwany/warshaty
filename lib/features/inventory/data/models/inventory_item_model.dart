import 'package:warshaty/core/database/app_database.dart'; // Drift generated class
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';

class InventoryItemModel extends InventoryItemEntity {
  const InventoryItemModel({
    required super.id,
    required super.name,
    required super.quantity,
    required super.minQuantity,
    required super.purchasePrice,
    required super.sellingPrice,
    required super.createdAt,
    super.partNumber,
    super.barcode,
    super.notes,
  });

  factory InventoryItemModel.fromDb(InventoryData row) {
    return InventoryItemModel(
      id: row.id,
      name: row.name,
      partNumber: row.partNumber,
      barcode: row.barcode,
      quantity: row.quantity,
      minQuantity: row.minQuantity,
      purchasePrice: row.purchasePrice,
      sellingPrice: row.sellingPrice,
      notes: row.notes,
      createdAt: row.createdAt,
    );
  }
}
