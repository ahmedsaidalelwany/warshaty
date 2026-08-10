import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/services/backup_service.dart';

class RepairWithCustomer {
  final Repair repair;
  final Customer customer;
  RepairWithCustomer({required this.repair, required this.customer});
}

class RepairDetailsData {
  final Repair repair;
  final Customer customer;
  final List<RepairPart> parts;
  final List<Payment> payments;

  RepairDetailsData({
    required this.repair,
    required this.customer,
    required this.parts,
    required this.payments,
  });
}

final repairRepositoryProvider = Provider<RepairRepository>((ref) {
  return RepairRepository(ref.watch(databaseProvider));
});

final repairsStreamProvider = StreamProvider<List<RepairWithCustomer>>((ref) {
  return ref.watch(repairRepositoryProvider).watchRepairs();
});

final activeRepairsStreamProvider = StreamProvider<List<RepairWithCustomer>>((ref) {
  return ref.watch(repairRepositoryProvider).watchActiveRepairs();
});

final repairDetailsStreamProvider = StreamProvider.family<RepairDetailsData?, int>((ref, repairId) {
  return ref.watch(repairRepositoryProvider).watchRepairDetails(repairId);
});

class RepairRepository {
  final AppDatabase _db;

  RepairRepository(this._db);

  Stream<List<RepairWithCustomer>> watchRepairs() {
    final query = _db.select(_db.repairs).join([
      innerJoin(_db.customers, _db.customers.id.equalsExp(_db.repairs.customerId)),
    ])..orderBy([OrderingTerm.desc(_db.repairs.createdAt)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return RepairWithCustomer(
          repair: row.readTable(_db.repairs),
          customer: row.readTable(_db.customers),
        );
      }).toList();
    });
  }

  Stream<List<RepairWithCustomer>> watchActiveRepairs() {
    final query = _db.select(_db.repairs).join([
      innerJoin(_db.customers, _db.customers.id.equalsExp(_db.repairs.customerId)),
    ])
      ..where(_db.repairs.status.isNotIn(['delivered']))
      ..orderBy([OrderingTerm.desc(_db.repairs.createdAt)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return RepairWithCustomer(
          repair: row.readTable(_db.repairs),
          customer: row.readTable(_db.customers),
        );
      }).toList();
    });
  }

  Stream<RepairDetailsData?> watchRepairDetails(int repairId) async* {
    yield await getRepairDetails(repairId);
    await for (final _ in _db.tableUpdates(const TableUpdateQuery.any())) {
      yield await getRepairDetails(repairId);
    }
  }

  Future<RepairDetailsData?> getRepairDetails(int repairId) async {
    final repair = await (_db.select(_db.repairs)..where((t) => t.id.equals(repairId))).getSingleOrNull();
    if (repair == null) return null;

    final customer = await (_db.select(_db.customers)..where((t) => t.id.equals(repair.customerId))).getSingle();
    final parts = await (_db.select(_db.repairParts)..where((t) => t.repairId.equals(repairId))).get();
    final payments = await (_db.select(_db.payments)..where((t) => t.repairId.equals(repairId))).get();

    return RepairDetailsData(
      repair: repair,
      customer: customer,
      parts: parts,
      payments: payments,
    );
  }

  Future<int> createRepair({
    required RepairsCompanion repair,
    required List<RepairPartsCompanion> parts,
  }) async {
    return await _db.transaction(() async {
      final repairId = await _db.into(_db.repairs).insert(repair);

      for (final p in parts) {
        await _db.into(_db.repairParts).insert(p.copyWith(repairId: Value(repairId)));
        
        // Decrement inventory stock if partId is provided
        if (p.partId.value != null) {
          final partId = p.partId.value!;
          final qty = p.quantity.value;
          final item = await (_db.select(_db.inventory)..where((t) => t.id.equals(partId))).getSingleOrNull();
          if (item != null) {
            final newQty = (item.quantity - qty).clamp(0, 99999);
            await _db.update(_db.inventory).replace(item.copyWith(quantity: newQty));
          }
        }
      }

      // Record initial payment if paidAmount > 0
      final paid = repair.paidAmount.value;
      if (paid > 0) {
        await _db.into(_db.payments).insert(PaymentsCompanion.insert(
          customerId: repair.customerId.value,
          repairId: Value(repairId),
          amount: paid,
          paymentDate: Value(DateTime.now()),
          notes: const Value('دفعة أولية عند التسليم / Initial payment'),
        ));
      }

      return repairId;
    });
  }

  Future<void> updateRepairStatus(int repairId, String status) async {
    final repair = await (_db.select(_db.repairs)..where((t) => t.id.equals(repairId))).getSingleOrNull();
    if (repair != null) {
      await _db.update(_db.repairs).replace(
        repair.copyWith(
          status: status,
          updatedAt: Value(DateTime.now()),
        ),
      );
    }
  }

  Future<void> addPayment({
    required int repairId,
    required int customerId,
    required double amount,
    String? notes,
  }) async {
    await _db.transaction(() async {
      final repair = await (_db.select(_db.repairs)..where((t) => t.id.equals(repairId))).getSingleOrNull();
      if (repair != null) {
        final newPaid = repair.paidAmount + amount;
        final newRemaining = (repair.totalCost - newPaid).clamp(0.0, 999999.0);

        await _db.update(_db.repairs).replace(
          repair.copyWith(
            paidAmount: newPaid,
            remainingAmount: newRemaining,
            updatedAt: Value(DateTime.now()),
          ),
        );

        await _db.into(_db.payments).insert(PaymentsCompanion.insert(
          customerId: customerId,
          repairId: Value(repairId),
          amount: amount,
          paymentDate: Value(DateTime.now()),
          notes: Value(notes),
        ));
      }
    });
  }

  Future<void> deleteRepair(int repairId) async {
    await _db.transaction(() async {
      // Restore inventory quantities
      final parts = await (_db.select(_db.repairParts)..where((t) => t.repairId.equals(repairId))).get();
      for (final p in parts) {
        if (p.partId != null) {
          final item = await (_db.select(_db.inventory)..where((t) => t.id.equals(p.partId!))).getSingleOrNull();
          if (item != null) {
            final newQty = (item.quantity + p.quantity).clamp(0, 99999);
            await _db.update(_db.inventory).replace(item.copyWith(quantity: newQty));
          }
        }
      }

      // Delete payments specifically linked to this repair
      await (_db.delete(_db.payments)..where((t) => t.repairId.equals(repairId))).go();

      // Delete the repair itself (this cascades to repairParts)
      await (_db.delete(_db.repairs)..where((t) => t.id.equals(repairId))).go();
    });
  }
}
