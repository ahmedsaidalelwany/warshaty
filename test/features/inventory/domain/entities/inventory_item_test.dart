import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';

void main() {
  group('InventoryItemEntity', () {
    test(
      'isLowStock is true when quantity is strictly less than minQuantity',
      () {
        final item = InventoryItemEntity(
          id: 1,
          name: 'Oil',
          quantity: 1,
          minQuantity: 5,
          purchasePrice: 10,
          sellingPrice: 15,
          createdAt: DateTime.now(),
        );
        expect(item.isLowStock, true);
      },
    );

    test('isLowStock is true when quantity equals minQuantity (boundary)', () {
      final item = InventoryItemEntity(
        id: 1,
        name: 'Oil',
        quantity: 5,
        minQuantity: 5,
        purchasePrice: 10,
        sellingPrice: 15,
        createdAt: DateTime.now(),
      );
      expect(item.isLowStock, true);
    });

    test(
      'isLowStock is false when quantity is strictly greater than minQuantity',
      () {
        final item = InventoryItemEntity(
          id: 1,
          name: 'Oil',
          quantity: 6,
          minQuantity: 5,
          purchasePrice: 10,
          sellingPrice: 15,
          createdAt: DateTime.now(),
        );
        expect(item.isLowStock, false);
      },
    );

    test(
      'isLowStock is true for negative quantities (invariant violation checking)',
      () {
        final item = InventoryItemEntity(
          id: 1,
          name: 'Oil',
          quantity: -2,
          minQuantity: 0,
          purchasePrice: 10,
          sellingPrice: 15,
          createdAt: DateTime.now(),
        );
        expect(item.isLowStock, true);
      },
    );

    test('isLowStock works with 0 minQuantity threshold', () {
      final item = InventoryItemEntity(
        id: 1,
        name: 'Oil',
        quantity: 0,
        minQuantity: 0,
        purchasePrice: 10,
        sellingPrice: 15,
        createdAt: DateTime.now(),
      );
      expect(item.isLowStock, true);
    });
  });
}
