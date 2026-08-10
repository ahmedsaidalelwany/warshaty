import 'package:drift/drift.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../domain/entities/customer_entity.dart';
import '../domain/repositories/customer_repository.dart';

/// Drift-backed implementation of [CustomerRepository].
///
/// Maps between Drift database types and pure domain entities.
/// All Drift-specific types are contained within this file.
class CustomerRepositoryImpl implements CustomerRepository {
  final AppDatabase _db;

  CustomerRepositoryImpl(this._db);

  // ─── Mappers ─────────────────────────────────────────────────

  CustomerEntity _toEntity(Customer row) {
    return CustomerEntity(
      id: row.id,
      name: row.name,
      phone: row.phone,
      address: row.address,
      notes: row.notes,
      createdAt: row.createdAt,
    );
  }

  // ─── Read Operations ─────────────────────────────────────────

  @override
  Stream<List<CustomerEntity>> watchAll() {
    return (_db.select(_db.customers)
          ..orderBy([(t) => OrderingTerm(expression: t.name, mode: OrderingMode.asc)]))
        .watch()
        .map((rows) => rows.map(_toEntity).toList());
  }

  @override
  Stream<CustomerEntity?> watchById(int id) {
    return (_db.select(_db.customers)..where((t) => t.id.equals(id)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : _toEntity(row));
  }

  @override
  Future<List<CustomerEntity>> search(String query) async {
    if (query.trim().isEmpty) {
      final rows = await (_db.select(_db.customers)..limit(AppConstants.searchQueryLimit)).get();
      return rows.map(_toEntity).toList();
    }
    final q = '%${query.trim()}%';
    final rows = await (_db.select(_db.customers)
          ..where((t) => t.name.like(q) | t.phone.like(q))
          ..limit(AppConstants.searchQueryLimit))
        .get();
    return rows.map(_toEntity).toList();
  }

  @override
  Future<CustomerEntity?> getById(int id) async {
    final row = await (_db.select(_db.customers)..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toEntity(row);
  }

  // ─── Write Operations ────────────────────────────────────────

  @override
  Future<int> add(CustomerParams params) {
    return _db.into(_db.customers).insert(CustomersCompanion(
      name: Value(params.name),
      phone: Value(params.phone),
      address: Value(params.address),
      notes: Value(params.notes),
    ));
  }

  @override
  Future<bool> update(int id, CustomerParams params) async {
    final existing = await (_db.select(_db.customers)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null) return false;
    return _db.update(_db.customers).replace(existing.copyWith(
      name: params.name,
      phone: params.phone,
      address: Value(params.address),
      notes: Value(params.notes),
    ));
  }

  @override
  Future<void> delete(int id) async {
    await _db.transaction(() async {
      final repairs = await (_db.select(_db.repairs)..where((t) => t.customerId.equals(id))).get();
      for (final r in repairs) {
        final parts = await (_db.select(_db.repairParts)..where((t) => t.repairId.equals(r.id))).get();
        for (final p in parts) {
          if (p.partId != null) {
            final item = await (_db.select(_db.inventory)..where((t) => t.id.equals(p.partId!))).getSingleOrNull();
            if (item != null) {
              final newQty = (item.quantity + p.quantity).clamp(0, AppConstants.maxStockQuantity);
              await _db.update(_db.inventory).replace(item.copyWith(quantity: newQty));
            }
          }
        }
      }
      await (_db.delete(_db.customers)..where((t) => t.id.equals(id))).go();
    });
  }

  @override
  Future<double> getDebt(int customerId) async {
    final repairs = await (_db.select(_db.repairs)..where((t) => t.customerId.equals(customerId))).get();
    return repairs.fold<double>(0.0, (sum, r) => sum + r.remainingAmount);
  }
}
