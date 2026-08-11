import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';

void main() {
  group('CustomerEntity', () {
    test('creates a customer with required fields', () {
      final customer = CustomerEntity(
        id: 1,
        name: 'Ahmed',
        phone: '01000000000',
        createdAt: DateTime(2026, 1, 1),
      );

      expect(customer.id, 1);
      expect(customer.name, 'Ahmed');
      expect(customer.phone, '01000000000');
      expect(customer.createdAt, DateTime(2026, 1, 1));
    });

    test('supports optional fields', () {
      final customer = CustomerEntity(
        id: 2,
        name: 'Mohamed',
        phone: '01111111111',
        address: 'Kafr El Sheikh',
        notes: 'Regular customer',
        createdAt: DateTime(2026, 2, 1),
      );

      expect(customer.address, 'Kafr El Sheikh');
      expect(customer.notes, 'Regular customer');
    });
  });
}
