import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/backup_service.dart';

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(ref.watch(databaseProvider));
});

final customersStreamProvider = StreamProvider<List<Customer>>((ref) {
  return ref.watch(customerRepositoryProvider).watchCustomers();
});

final customerDetailsStreamProvider = StreamProvider.family<Customer?, int>((ref, id) {
  return ref.watch(customerRepositoryProvider).watchCustomerById(id);
});

class CustomerRepository {
  final AppDatabase _db;

  CustomerRepository(this._db);

  Stream<List<Customer>> watchCustomers() {
    return (_db.select(_db.customers)
          ..orderBy([(t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc)]))
        .watch();
  }

  Stream<Customer?> watchCustomerById(int id) {
    return (_db.select(_db.customers)..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<List<Customer>> searchCustomers(String query) {
    if (query.trim().isEmpty) {
      return (_db.select(_db.customers)..limit(50)).get();
    }
    final q = '%${query.trim()}%';
    return (_db.select(_db.customers)
          ..where((t) => t.name.like(q) | t.phone.like(q))
          ..limit(50))
        .get();
  }

  Future<Customer?> getCustomerById(int id) {
    return (_db.select(_db.customers)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> addCustomer(CustomersCompanion customer) {
    return _db.into(_db.customers).insert(customer);
  }

  Future<bool> updateCustomer(Customer customer) {
    return _db.update(_db.customers).replace(customer);
  }

  Future<void> deleteCustomer(int id) async {
    await _db.transaction(() async {
      // Find all repairs for this customer
      final repairs = await (_db.select(_db.repairs)..where((t) => t.customerId.equals(id))).get();
      for (final r in repairs) {
        // Find parts for each repair and restore inventory
        final parts = await (_db.select(_db.repairParts)..where((t) => t.repairId.equals(r.id))).get();
        for (final p in parts) {
          if (p.partId != null) {
            final item = await (_db.select(_db.inventory)..where((t) => t.id.equals(p.partId!))).getSingleOrNull();
            if (item != null) {
              final newQty = (item.quantity + p.quantity).clamp(0, 99999);
              await _db.update(_db.inventory).replace(item.copyWith(quantity: newQty));
            }
          }
        }
      }
      // Finally, delete the customer. SQLite cascade will handle deleting repairs, repair_parts, and payments.
      await (_db.delete(_db.customers)..where((t) => t.id.equals(id))).go();
    });
  }

  Future<double> getCustomerDebt(int customerId) async {
    final repairs = await (_db.select(_db.repairs)
          ..where((t) => t.customerId.equals(customerId)))
        .get();
    final totalRemaining = repairs.fold(0.0, (sum, r) => sum + r.remainingAmount);
    return totalRemaining;
  }
}
