import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';

void main() {
  group('RepairPartEntity', () {
    test('totalPrice calculates correctly with positive integers', () {
      const part = RepairPartEntity(
        id: 1,
        repairId: 1,
        partName: 'Spark Plug',
        quantity: 2,
        unitPrice: 15,
      );
      expect(part.totalPrice, 30.0);
    });

    test('totalPrice calculates correctly with floats', () {
      const part = RepairPartEntity(
        id: 1,
        repairId: 1,
        partName: 'Oil',
        quantity: 3,
        unitPrice: 12.5,
      );
      expect(part.totalPrice, 37.5);
    });

    test('totalPrice is zero if quantity is zero', () {
      const part = RepairPartEntity(
        id: 1,
        repairId: 1,
        partName: 'Part',
        quantity: 0,
        unitPrice: 100,
      );
      expect(part.totalPrice, 0.0);
    });
  });

  group('RepairEntity Financial Calculations', () {
    const customer = RepairCustomerInfo(id: 1, name: 'Ali', phone: '123');

    test('calculates correct totals with no parts and no payments', () {
      final repair = RepairEntity(
        id: 1,
        customer: customer,
        bikeModel: 'Yamaha',
        problemDescription: 'Fix',
        createdAt: DateTime.now(),
        status: RepairStatus.pending,
        laborCost: 50,
      );

      expect(repair.partsCost, 0.0);
      expect(repair.totalCost, 50.0); // Only labor
      expect(repair.paidAmount, 0.0);
      expect(repair.remainingAmount, 50.0);
    });

    test('calculates correct totals with parts and no payments', () {
      final repair = RepairEntity(
        id: 1,
        customer: customer,
        bikeModel: 'Yamaha',
        problemDescription: 'Fix',
        createdAt: DateTime.now(),
        status: RepairStatus.pending,
        laborCost: 50,
        parts: const [
          RepairPartEntity(
            id: 1,
            repairId: 1,
            partName: 'P1',
            quantity: 2,
            unitPrice: 20, // Total = 40
          ),
          RepairPartEntity(
            id: 2,
            repairId: 1,
            partName: 'P2',
            quantity: 1,
            unitPrice: 15.5, // Total = 15.5
          ),
        ], // partsCost = 55.5
      );

      expect(repair.partsCost, 55.5);
      expect(repair.totalCost, 105.5); // 50 + 55.5
      expect(repair.paidAmount, 0.0);
      expect(repair.remainingAmount, 105.5);
    });

    test('calculates correct totals with partial payments', () {
      final repair = RepairEntity(
        id: 1,
        customer: customer,
        bikeModel: 'Yamaha',
        problemDescription: 'Fix',
        createdAt: DateTime.now(),
        status: RepairStatus.pending,
        laborCost: 100, // totalCost = 100
        payments: [
          PaymentEntity(
            id: 1,
            customerId: 1,
            repairId: 1,
            amount: 20,
            paymentDate: DateTime.now(),
          ),
          PaymentEntity(
            id: 2,
            customerId: 1,
            repairId: 1,
            amount: 30.5,
            paymentDate: DateTime.now(),
          ),
        ], // paid = 50.5
      );

      expect(repair.paidAmount, 50.5);
      expect(repair.remainingAmount, 49.5); // 100 - 50.5
    });

    test('calculates correct totals with full payment', () {
      final repair = RepairEntity(
        id: 1,
        customer: customer,
        bikeModel: 'Yamaha',
        problemDescription: 'Fix',
        createdAt: DateTime.now(),
        status: RepairStatus.pending,
        laborCost: 100,
        payments: [
          PaymentEntity(
            id: 1,
            customerId: 1,
            amount: 100,
            paymentDate: DateTime.now(),
          ),
        ],
      );

      expect(repair.remainingAmount, 0.0);
    });

    test('allows negative remainingAmount on overpayment (credit)', () {
      // NOTE: Our invariant check in usecases will enforce business rules,
      // but the pure entity math should just reflect total - paid exactly.
      final repair = RepairEntity(
        id: 1,
        customer: customer,
        bikeModel: 'Yamaha',
        problemDescription: 'Fix',
        createdAt: DateTime.now(),
        status: RepairStatus.pending,
        laborCost: 100,
        payments: [
          PaymentEntity(
            id: 1,
            customerId: 1,
            amount: 120,
            paymentDate: DateTime.now(),
          ),
        ],
      );

      expect(repair.remainingAmount, -20.0);
    });

    test('handles extreme large values without crashing', () {
      final repair = RepairEntity(
        id: 1,
        customer: customer,
        bikeModel: 'Yamaha',
        problemDescription: 'Fix',
        createdAt: DateTime.now(),
        status: RepairStatus.pending,
        laborCost: 999999999.99,
        parts: const [
          RepairPartEntity(
            id: 1,
            repairId: 1,
            partName: 'Gold Engine',
            quantity: 2,
            unitPrice: 500000000, // 1 billion
          ),
        ],
      );

      expect(repair.totalCost, 1999999999.99);
      expect(repair.remainingAmount, 1999999999.99);
    });
  });
}
