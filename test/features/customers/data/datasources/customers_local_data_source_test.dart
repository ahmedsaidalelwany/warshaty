import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/customers/data/datasources/customers_local_data_source.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';

void main() {
  late AppDatabase database;
  late CustomersLocalDataSourceImpl dataSource;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = CustomersLocalDataSourceImpl(database);

    // Insert dummy data
    await dataSource.add(const CustomerParams(name: 'Ahmed', phone: '010111'));
    await dataSource.add(const CustomerParams(name: 'Sami', phone: '010222'));
    await dataSource.add(
      const CustomerParams(name: 'Ali Ahmed', phone: '010333'),
    );
    await dataSource.add(
      const CustomerParams(name: 'Youssef', phone: '011222'),
    );
  });

  tearDown(() async {
    await database.close();
  });

  group('SearchCustomers', () {
    test('returns all customers when query is empty', () async {
      final results = await dataSource.search('');
      expect(results.length, 4);
    });

    test('returns customers matching exact name', () async {
      final results = await dataSource.search('Ahmed');
      // Should match 'Ahmed' and 'Ali Ahmed'
      expect(results.length, 2);
      expect(results.any((c) => c.name == 'Ahmed'), true);
      expect(results.any((c) => c.name == 'Ali Ahmed'), true);
    });

    test('returns customers matching partial name', () async {
      final results = await dataSource.search('Ahme');
      expect(results.length, 2);
    });

    test('returns customers matching exact phone', () async {
      final results = await dataSource.search('010111');
      expect(results.length, 1);
      expect(results.first.name, 'Ahmed');
    });

    test('returns customers matching partial phone', () async {
      final results = await dataSource.search('010');
      // Should match 010111, 010222, 010333
      expect(results.length, 3);
    });

    test('returns empty list when no match', () async {
      final results = await dataSource.search('Zaki');
      expect(results, isEmpty);
    });
  });

  group('Referential Integrity', () {
    test(
      'deleting a customer returns deleted inventory stock back if they had active repairs',
      () async {
        // Create an inventory item with 10 stock
        final item = InventoryCompanion.insert(
          name: 'Tire',
          quantity: const Value(10),
        );
        final itemId = await database.into(database.inventory).insert(item);

        // Create a customer
        final customerId = await dataSource.add(
          const CustomerParams(name: 'Temp', phone: '123'),
        );

        // Create a repair for this customer
        final repairId = await database
            .into(database.repairs)
            .insert(
              RepairsCompanion.insert(
                customerId: customerId,
                bikeModel: 'Yamaha',
                problemDescription: 'Fix',
              ),
            );

        // Add part to repair, reducing stock conceptually.
        // Wait, the delete() method in CustomersLocalDataSourceImpl explicitly RESTORES stock!
        // Let's test that custom logic:
        await database
            .into(database.repairParts)
            .insert(
              RepairPartsCompanion.insert(
                repairId: repairId,
                partId: Value(itemId),
                partName: 'Tire',
                quantity: const Value(2), // We used 2 tires
              ),
            );

        // Delete the customer using the DataSource
        await dataSource.delete(customerId);

        // Verify customer is deleted
        final c = await dataSource.getById(customerId);
        expect(c == null, true);

        // Verify the custom delete logic restored the stock (10 + 2 = 12)
        final restoredItem = await (database.select(
          database.inventory,
        )..where((t) => t.id.equals(itemId))).getSingle();
        expect(restoredItem.quantity, 12);
      },
    );
  });
}
