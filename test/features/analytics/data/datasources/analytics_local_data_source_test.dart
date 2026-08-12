import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/features/analytics/data/datasources/analytics_local_data_source.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';

void main() {
  late AppDatabase db;
  late AnalyticsLocalDataSourceImpl dataSource;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dataSource = AnalyticsLocalDataSourceImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Revenue Report', () {
    test(
      'aggregates correctly and enforces inclusive/exclusive boundaries',
      () async {
        // Setup range: Jan 1, 2023 to Mar 1, 2023
        final startDate = DateTime(2023);
        final endDate = DateTime(2023, 3);
        final range = DateRange(start: startDate, end: endDate);

        final customerId = await db
            .into(db.customers)
            .insert(
              CustomersCompanion.insert(
                name: 'Test Customer',
                phone: '123456789',
              ),
            );

        final repairId = await db
            .into(db.repairs)
            .insert(
              RepairsCompanion.insert(
                customerId: customerId,
                bikeModel: 'Yamaha',
                problemDescription: 'Fix',
              ),
            );

        // Payment 1: Exactly at startDate -> INCLUDED (Month 1)
        await db
            .into(db.payments)
            .insert(
              PaymentsCompanion.insert(
                customerId: customerId,
                repairId: Value(repairId),
                amount: 10,
                paymentDate: Value(startDate),
              ),
            );

        // Payment 2: Same month as payment 1 -> INCLUDED (Month 1, aggregated)
        await db
            .into(db.payments)
            .insert(
              PaymentsCompanion.insert(
                customerId: customerId,
                repairId: Value(repairId),
                amount: 20,
                paymentDate: Value(DateTime(2023, 1, 15)),
              ),
            );

        // Payment 3: Exactly at endDate -> EXCLUDED
        await db
            .into(db.payments)
            .insert(
              PaymentsCompanion.insert(
                customerId: customerId,
                repairId: Value(repairId),
                amount: 100,
                paymentDate: Value(endDate),
              ),
            );

        // Payment 4: Outside range -> EXCLUDED
        await db
            .into(db.payments)
            .insert(
              PaymentsCompanion.insert(
                customerId: customerId,
                repairId: Value(repairId),
                amount: 200,
                paymentDate: Value(DateTime(2022, 12, 31, 23, 59, 59)),
              ),
            );

        final report = await dataSource.getRevenueReport(range);

        // Months included: Jan, Feb, Mar (backfilled)
        // Jan: 10 + 20 = 30
        // Feb: 0
        // Mar: 0 (since endDate exactly at Mar 1 is excluded)
        expect(report.totalRevenue, 30.0);
        expect(report.points.length, 3);

        expect(report.points[0].period.month, 1);
        expect(report.points[0].revenue, 30.0);

        expect(report.points[1].period.month, 2);
        expect(report.points[1].revenue, 0.0);

        expect(report.points[2].period.month, 3);
        expect(report.points[2].revenue, 0.0);
      },
    );
  });

  group('Inventory Performance Report', () {
    test(
      'aggregates parts across repairs without row multiplication',
      () async {
        // 1. Seed Inventory
        final partX = await db
            .into(db.inventory)
            .insert(InventoryCompanion.insert(name: 'Part X'));
        final partY = await db
            .into(db.inventory)
            .insert(InventoryCompanion.insert(name: 'Part Y'));
        final partZ = await db
            .into(db.inventory)
            .insert(InventoryCompanion.insert(name: 'Part Z'));
        await db
            .into(db.inventory)
            .insert(
              InventoryCompanion.insert(name: 'Unsold'),
            ); // should not appear

        final customerId = await db
            .into(db.customers)
            .insert(CustomersCompanion.insert(name: 'Customer', phone: '123'));

        // Repair A
        final repairA = await db
            .into(db.repairs)
            .insert(
              RepairsCompanion.insert(
                customerId: customerId,
                bikeModel: 'A',
                problemDescription: 'A',
              ),
            );
        // Part X in Repair A: qty 2, price 10 => 20
        await db
            .into(db.repairParts)
            .insert(
              RepairPartsCompanion.insert(
                repairId: repairA,
                partId: Value(partX),
                partName: 'Part X',
                quantity: const Value(2),
                unitPrice: const Value(10),
              ),
            );
        // Part Y in Repair A: qty 1, price 50 => 50
        await db
            .into(db.repairParts)
            .insert(
              RepairPartsCompanion.insert(
                repairId: repairA,
                partId: Value(partY),
                partName: 'Part Y',
                quantity: const Value(1),
                unitPrice: const Value(50),
              ),
            );

        // Repair B
        final repairB = await db
            .into(db.repairs)
            .insert(
              RepairsCompanion.insert(
                customerId: customerId,
                bikeModel: 'B',
                problemDescription: 'B',
              ),
            );
        // Part X in Repair B: qty 3, price 10 => 30
        await db
            .into(db.repairParts)
            .insert(
              RepairPartsCompanion.insert(
                repairId: repairB,
                partId: Value(partX),
                partName: 'Part X',
                quantity: const Value(3),
                unitPrice: const Value(10),
              ),
            );
        // Part Z in Repair B: qty 1, price 100 => 100
        await db
            .into(db.repairParts)
            .insert(
              RepairPartsCompanion.insert(
                repairId: repairB,
                partId: Value(partZ),
                partName: 'Part Z',
                quantity: const Value(1),
                unitPrice: const Value(100),
              ),
            );

        final report = await dataSource.getInventoryPerformanceReport();

        // Part X: qty 5, revenue 50
        // Part Y: qty 1, revenue 50
        // Part Z: qty 1, revenue 100
        // Unsold should not be present (INNER JOIN)

        expect(report.items.length, 3);

        // Order is revenueGenerated DESC, itemName ASC
        // Z (100) -> X (50, P->X) -> Y (50, P->Y)
        expect(report.items[0].itemName, 'Part Z');
        expect(report.items[0].quantitySold, 1);
        expect(report.items[0].revenueGenerated, 100.0);

        expect(report.items[1].itemName, 'Part X');
        expect(report.items[1].quantitySold, 5);
        expect(report.items[1].revenueGenerated, 50.0);

        expect(report.items[2].itemName, 'Part Y');
        expect(report.items[2].quantitySold, 1);
        expect(report.items[2].revenueGenerated, 50.0);
      },
    );
  });

  group('Customer Activity Report', () {
    test(
      'aggregates payments and repairs independently avoiding row multiplication',
      () async {
        // Seed Customers
        final c1 = await db
            .into(db.customers)
            .insert(
              CustomersCompanion.insert(name: 'Multi Customer', phone: '123'),
            );
        final c2 = await db
            .into(db.customers)
            .insert(
              CustomersCompanion.insert(
                name: 'Zero Repairs Customer',
                phone: '123',
              ),
            );
        final c3 = await db
            .into(db.customers)
            .insert(
              CustomersCompanion.insert(
                name: 'Zero Payments Customer',
                phone: '123',
              ),
            );
        final c4 = await db
            .into(db.customers)
            .insert(
              CustomersCompanion.insert(
                name: 'Overpaid Customer',
                phone: '123',
              ),
            );

        // c1: 2 Repairs, 2 Payments
        await db
            .into(db.repairs)
            .insert(
              RepairsCompanion.insert(
                customerId: c1,
                bikeModel: 'A',
                problemDescription: 'A',
                totalCost: const Value(100),
                paidAmount: const Value(50),
              ),
            );
        await db
            .into(db.repairs)
            .insert(
              RepairsCompanion.insert(
                customerId: c1,
                bikeModel: 'B',
                problemDescription: 'B',
                totalCost: const Value(200),
                paidAmount: const Value(50),
              ),
            );
        // totalCost = 300, totalPaid (in repairs) = 100, Debt = 200

        await db
            .into(db.payments)
            .insert(PaymentsCompanion.insert(customerId: c1, amount: 40));
        await db
            .into(db.payments)
            .insert(PaymentsCompanion.insert(customerId: c1, amount: 60));
        // totalSpent = 100

        // c2: 0 Repairs, 1 Payment
        await db
            .into(db.payments)
            .insert(PaymentsCompanion.insert(customerId: c2, amount: 300));

        // c3: 1 Repair, 0 Payments
        await db
            .into(db.repairs)
            .insert(
              RepairsCompanion.insert(
                customerId: c3,
                bikeModel: 'C',
                problemDescription: 'C',
                totalCost: const Value(500),
                paidAmount: const Value(0),
              ),
            );

        // c4: 1 Repair totalCost=100, paidAmount=150
        await db
            .into(db.repairs)
            .insert(
              RepairsCompanion.insert(
                customerId: c4,
                bikeModel: 'D',
                problemDescription: 'D',
                totalCost: const Value(100),
                paidAmount: const Value(150),
              ),
            );

        final report = await dataSource.getCustomerActivityReport();
        expect(report.customers.length, 4);

        // Order: totalSpent DESC, repairCount DESC
        // 1. c2 (totalSpent 300, repairCount 0)
        // 2. c1 (totalSpent 100, repairCount 2)
        // 3. c3 (totalSpent 0, repairCount 1)
        // 4. c4 (totalSpent 0, repairCount 1) -- ties c3, but Overpaid vs Zero Payments (alphabetical: Overpaid < Zero Payments)

        final resC2 = report.customers[0];
        expect(resC2.customerName, 'Zero Repairs Customer');
        expect(resC2.totalSpent, 300.0);
        expect(resC2.outstandingDebt, 0.0); // totalCost 0 - totalPaid 0 = 0
        expect(resC2.repairCount, 0);

        final resC1 = report.customers[1];
        expect(resC1.customerName, 'Multi Customer');
        expect(resC1.totalSpent, 100.0);
        expect(
          resC1.outstandingDebt,
          200.0,
        ); // totalCost(300) - totalPaid(100) = 200. Row mult avoided.
        expect(resC1.repairCount, 2);

        final resC4 = report.customers[2];
        expect(resC4.customerName, 'Overpaid Customer');
        expect(resC4.totalSpent, 0.0);
        expect(resC4.outstandingDebt, 0.0); // 100 - 150 = -50 -> clamped to 0
        expect(resC4.repairCount, 1);

        final resC3 = report.customers[3];
        expect(resC3.customerName, 'Zero Payments Customer');
        expect(resC3.totalSpent, 0.0);
        expect(resC3.outstandingDebt, 500.0); // 500 - 0 = 500
        expect(resC3.repairCount, 1);
      },
    );
  });
}
