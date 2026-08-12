import 'dart:async';

import 'package:drift/drift.dart';
import 'package:warshaty/core/constants/app_constants.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/services/widget_sync_service.dart';
import 'package:warshaty/features/customers/data/models/customer_model.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart'; // For CustomerRepairInfo, CustomerPaymentInfo

abstract class CustomersLocalDataSource {
  Stream<List<CustomerModel>> watchAll();
  Stream<CustomerModel?> watchById(int id);
  Future<List<CustomerModel>> search(String query);
  Future<CustomerModel?> getById(int id);
  Future<int> add(CustomerParams params);
  Future<bool> update(int id, CustomerParams params);
  Future<void> delete(int id);
  Future<double> getDebt(int customerId);
  Future<List<CustomerRepairInfo>> getCustomerRepairs(int customerId);
  Future<List<CustomerPaymentInfo>> getCustomerPayments(int customerId);
}

class CustomersLocalDataSourceImpl implements CustomersLocalDataSource {
  CustomersLocalDataSourceImpl(this._db, [this._widgetSyncService]);
  final AppDatabase _db;
  final WidgetSyncService? _widgetSyncService;

  @override
  Stream<List<CustomerModel>> watchAll() {
    return (_db.select(_db.customers)
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .watch()
        .map((rows) => rows.map(CustomerModel.fromDb).toList());
  }

  @override
  Stream<CustomerModel?> watchById(int id) {
    return (_db.select(_db.customers)..where((t) => t.id.equals(id)))
        .watchSingleOrNull()
        .map((row) => row == null ? null : CustomerModel.fromDb(row));
  }

  @override
  Future<List<CustomerModel>> search(String query) async {
    if (query.trim().isEmpty) {
      final rows = await (_db.select(
        _db.customers,
      )..limit(AppConstants.searchQueryLimit)).get();
      return rows.map(CustomerModel.fromDb).toList();
    }
    final q = '%${query.trim()}%';
    final rows =
        await (_db.select(_db.customers)
              ..where((t) => t.name.like(q) | t.phone.like(q))
              ..limit(AppConstants.searchQueryLimit))
            .get();
    return rows.map(CustomerModel.fromDb).toList();
  }

  @override
  Future<CustomerModel?> getById(int id) async {
    final row = await (_db.select(
      _db.customers,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : CustomerModel.fromDb(row);
  }

  @override
  Future<int> add(CustomerParams params) async {
    final id = await _db
        .into(_db.customers)
        .insert(
          CustomersCompanion(
            name: Value(params.name),
            phone: Value(params.phone),
            address: Value(params.address),
            notes: Value(params.notes),
          ),
        );
    await _widgetSyncService?.syncWidget();
    return id;
  }

  @override
  Future<bool> update(int id, CustomerParams params) async {
    final existing = await (_db.select(
      _db.customers,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing == null) return false;
    final updated = await _db
        .update(_db.customers)
        .replace(
          existing.copyWith(
            name: params.name,
            phone: params.phone,
            address: Value(params.address),
            notes: Value(params.notes),
          ),
        );
    if (updated) {
      await _widgetSyncService?.syncWidget();
    }
    return updated;
  }

  @override
  Future<void> delete(int id) async {
    await _db.transaction(() async {
      // 1. Stock return for used repair parts
      final repairs = await (_db.select(
        _db.repairs,
      )..where((t) => t.customerId.equals(id))).get();

      for (final r in repairs) {
        final parts = await (_db.select(
          _db.repairParts,
        )..where((t) => t.repairId.equals(r.id))).get();
        for (final p in parts) {
          if (p.partId != null) {
            final item = await (_db.select(
              _db.inventory,
            )..where((t) => t.id.equals(p.partId!))).getSingleOrNull();
            if (item != null) {
              final newQty = (item.quantity + p.quantity).clamp(
                0,
                AppConstants.maxStockQuantity,
              );
              await _db
                  .update(_db.inventory)
                  .replace(item.copyWith(quantity: newQty));
            }
          }
        }
        // Explicitly delete repair parts
        await (_db.delete(
          _db.repairParts,
        )..where((t) => t.repairId.equals(r.id))).go();
      }

      // 2. Explicitly delete customer's scheduled payments and payments
      await (_db.delete(
        _db.scheduledPayments,
      )..where((t) => t.customerId.equals(id))).go();
      await (_db.delete(
        _db.payments,
      )..where((t) => t.customerId.equals(id))).go();

      // 3. Delete customer's repairs
      await (_db.delete(
        _db.repairs,
      )..where((t) => t.customerId.equals(id))).go();

      // 4. Delete the customer row itself
      await (_db.delete(_db.customers)..where((t) => t.id.equals(id))).go();
    });
    await _widgetSyncService?.syncWidget();
  }

  @override
  Future<double> getDebt(int customerId) async {
    final repairs = await (_db.select(
      _db.repairs,
    )..where((t) => t.customerId.equals(customerId))).get();
    return repairs.fold<double>(0, (sum, r) => sum + r.remainingAmount);
  }

  @override
  Future<List<CustomerRepairInfo>> getCustomerRepairs(int customerId) async {
    final rows = await (_db.select(
      _db.repairs,
    )..where((t) => t.customerId.equals(customerId))).get();
    return rows
        .map(
          (r) => CustomerRepairInfo(
            id: r.id,
            bikeModel: r.bikeModel,
            problemDescription: r.problemDescription,
            totalCost: r.totalCost,
            remainingAmount: r.remainingAmount,
            status: r.status,
          ),
        )
        .toList();
  }

  @override
  Future<List<CustomerPaymentInfo>> getCustomerPayments(int customerId) async {
    final rows = await (_db.select(
      _db.payments,
    )..where((t) => t.customerId.equals(customerId))).get();
    return rows
        .map(
          (p) => CustomerPaymentInfo(
            id: p.id,
            amount: p.amount,
            notes: p.notes,
            paymentDate: p.paymentDate,
          ),
        )
        .toList();
  }
}
