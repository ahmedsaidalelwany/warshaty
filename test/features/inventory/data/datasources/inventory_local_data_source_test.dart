import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/inventory/data/datasources/inventory_local_data_source.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';

void main() {
  late AppDatabase database;
  late InventoryLocalDataSourceImpl dataSource;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = InventoryLocalDataSourceImpl(database);

    // Insert dummy data
    await dataSource.add(
      const InventoryItemParams(
        name: 'Engine Oil',
        partNumber: 'EO-123',
        quantity: 10,
        minQuantity: 2,
        purchasePrice: 15,
        sellingPrice: 20,
      ),
    );
    await dataSource.add(
      const InventoryItemParams(
        name: 'Brake Pads',
        partNumber: 'BP-456',
        quantity: 5,
        minQuantity: 5,
        purchasePrice: 25,
        sellingPrice: 40,
      ),
    );
    await dataSource.add(
      const InventoryItemParams(
        name: 'Spark Plug',
        quantity: 50,
        minQuantity: 10,
        purchasePrice: 5,
        sellingPrice: 10,
      ),
    );
  });

  tearDown(() async {
    await database.close();
  });

  group('SearchInventory', () {
    test('returns all items when query is empty', () async {
      final results = await dataSource.search('');
      expect(results.length, 3);
    });

    test('returns items matching exact name', () async {
      final results = await dataSource.search('Engine Oil');
      expect(results.length, 1);
      expect(results.first.name, 'Engine Oil');
    });

    test('returns items matching partial name', () async {
      final results = await dataSource.search('Brake');
      expect(results.length, 1);
      expect(results.first.name, 'Brake Pads');
    });

    test('returns items matching exact part number', () async {
      final results = await dataSource.search('EO-123');
      expect(results.length, 1);
      expect(results.first.name, 'Engine Oil');
    });

    test('returns items matching partial part number', () async {
      final results = await dataSource.search('456');
      expect(results.length, 1);
      expect(results.first.name, 'Brake Pads');
    });

    test('returns empty list when no match', () async {
      final results = await dataSource.search('Tire');
      expect(results, isEmpty);
    });
  });

  group('DeductStock Boundary Enforcement', () {
    test('deducts stock correctly when sufficient quantity exists', () async {
      // BP-456 has ID 2, quantity 5
      await dataSource.deductStock(2, 2);
      final item = await dataSource.getById(2);
      expect(item?.quantity, 3);
    });

    test(
      'deducts stock to exactly 0 when deduction equals current quantity',
      () async {
        await dataSource.deductStock(2, 5);
        final item = await dataSource.getById(2);
        expect(item?.quantity, 0);
      },
    );

    test(
      'clamps stock to 0 when deduction exceeds current quantity (Negative stock protection)',
      () async {
        await dataSource.deductStock(2, 10);
        final item = await dataSource.getById(2);
        // Even though we deducted 10 from 5, it should clamp to 0, not -5
        expect(item?.quantity, 0);
      },
    );
  });

  group('Barcode Functionality', () {
    test('getByBarcode returns item when match found', () async {
      await dataSource.add(
        const InventoryItemParams(
          name: 'Tire',
          barcode: '123456',
          quantity: 1,
          minQuantity: 1,
          purchasePrice: 10,
          sellingPrice: 15,
        ),
      );

      final result = await dataSource.getByBarcode('123456');
      expect(result, isNotNull);
      expect(result?.name, 'Tire');
    });

    test('getByBarcode returns null when no match', () async {
      final result = await dataSource.getByBarcode('999999');
      expect(result, isNull);
    });

    test('enforces duplicate data protection for barcode', () async {
      await dataSource.add(
        const InventoryItemParams(
          name: 'Unique Item 1',
          barcode: 'BARCODE1',
          quantity: 1,
          minQuantity: 1,
          purchasePrice: 10,
          sellingPrice: 15,
        ),
      );

      // Attempting to add another item with the same barcode should throw an exception
      try {
        await dataSource.add(
          const InventoryItemParams(
            name: 'Unique Item 2',
            barcode: 'BARCODE1', // Duplicate
            quantity: 1,
            minQuantity: 1,
            purchasePrice: 10,
            sellingPrice: 15,
          ),
        );
        fail('Should throw exception for duplicate barcode');
      } catch (e) {
        expect(e.toString().contains('UNIQUE constraint failed'), true);
      }
    });
  });
}
