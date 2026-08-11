import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';

void main() {
  const customer = RepairCustomerInfo(
    id: 1,
    name: 'Ahmed',
    phone: '01000000000',
  );

  group('RepairPartEntity', () {
    test('calculates total price from quantity and unit price', () {
      const part = RepairPartEntity(
        id: 1,
        repairId: 10,
        partName: 'Brake pad',
        quantity: 3,
        unitPrice: 125.50,
      );

      expect(part.totalPrice, 376.50);
    });

    test('returns zero total price when quantity is zero', () {
      const part = RepairPartEntity(
        id: 1,
        repairId: 10,
        partName: 'Brake pad',
        quantity: 0,
        unitPrice: 125.50,
      );

      expect(part.totalPrice, 0);
    });
  });

  group('RepairEntity calculations', () {
    test('calculates parts cost correctly', () {
      const repair = RepairEntity(
        id: 10,
        customer: customer,
        bikeModel: 'Honda',
        problemDescription: 'Brake issue',
        createdAt: DateTime(2026, 1, 1),
        status: RepairStatus.pending,
        laborCost: 200,
        parts: [
          RepairPartEntity(
            id: 1,
            repairId: 10,
            partName: 'Pad',
            quantity: 2,
            unitPrice: 100,
          ),
          RepairPartEntity(
            id: 2,
            repairId: 10,
            partName: 'Cable',
            quantity: 1,
            unitPrice: 50,
          ),
        ],
      );

      expect(repair.partsCost, 250);
      expect(repair.totalCost, 450);
    });

    test('calculates paid and remaining amounts', () {
      const repair = RepairEntity(
        id: 10,
        customer: customer,
        bikeModel: 'Honda',
        problemDescription: 'Brake issue',
        createdAt: DateTime(2026, 1, 1),
        status: RepairStatus.pending,
        laborCost: 200,
        parts: [
          RepairPartEntity(
            id: 1,
            repairId: 10,
            partName: 'Pad',
            quantity: 2,
            unitPrice: 100,
          ),
        ],
        payments: [
          PaymentEntity(
            id: 1,
            customerId: 1,
            amount: 150,
            paymentDate: DateTime(2026, 1, 2),
            repairId: 10,
          ),
          PaymentEntity(
            id: 2,
            customerId: 1,
            amount: 50,
            paymentDate: DateTime(2026, 1, 3),
            repairId: 10,
          ),
        ],
      );

      expect(repair.totalCost, 400);
      expect(repair.paidAmount, 200);
      expect(repair.remainingAmount, 200);
    });

    test('empty parts and payments produce zero derived amounts', () {
      const repair = RepairEntity(
        id: 10,
        customer: customer,
        bikeModel: 'Honda',
        problemDescription: 'Inspection',
        createdAt: DateTime(2026, 1, 1),
        status: RepairStatus.pending,
        laborCost: 300,
      );

      expect(repair.partsCost, 0);
      expect(repair.paidAmount, 0);
      expect(repair.totalCost, 300);
      expect(repair.remainingAmount, 300);
    });
  });
}
