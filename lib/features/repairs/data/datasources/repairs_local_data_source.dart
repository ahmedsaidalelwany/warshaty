import 'dart:async';

import 'package:drift/drift.dart';
import 'package:rxdart/rxdart.dart';
import 'package:warshaty/core/constants/app_constants.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/services/widget_sync_service.dart';
import 'package:warshaty/features/inventory/data/datasources/inventory_local_data_source.dart';
import 'package:warshaty/features/repairs/data/models/repair_model.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/repairs/domain/entities/operation_type.dart';

abstract class RepairsLocalDataSource {
  Stream<List<RepairModel>> watchAll();
  Stream<RepairModel?> watchById(int id);
  Future<RepairModel?> getById(int id);
  Future<int> add(RepairParams params);
  Future<int> createRepairWithDetails(
    RepairParams repair,
    List<AddRepairPartParams> parts,
    double initialPayment,
  );
  Future<bool> updateItem(int id, RepairParams params);
  Future<void> addPart(
    int repairId,
    int partId,
    int quantity,
    double unitPrice,
  );
  Future<void> removePart(int repairPartId);
  Future<void> addPayment(
    int repairId,
    int customerId,
    double amount,
    String? notes,
  );
  Future<void> deleteItem(int id);
  Future<List<RepairModel>> getRepairsByCustomer(int customerId);
}

class RepairsLocalDataSourceImpl implements RepairsLocalDataSource {
  RepairsLocalDataSourceImpl(
    this._db,
    this._inventoryLocalDataSource, [
    this._widgetSyncService,
  ]);
  final AppDatabase _db;
  final InventoryLocalDataSource _inventoryLocalDataSource;
  final WidgetSyncService? _widgetSyncService;

  RepairCustomerInfoModel _mapCustomer(Customer c) {
    return RepairCustomerInfoModel(id: c.id, name: c.name, phone: c.phone);
  }

  RepairPartInfoModel _mapInventory(InventoryData i) {
    return RepairPartInfoModel(
      id: i.id,
      name: i.name,
      partNumber: i.partNumber,
    );
  }

  RepairModel _mapRepair(
    Repair r,
    Customer c,
    List<RepairPartModel> parts,
    List<PaymentModel> payments,
  ) {
    return RepairModel(
      id: r.id,
      customer: _mapCustomer(c),
      bikeModel: r.bikeModel,
      bikePlate: r.bikePlate,
      problemDescription: r.problemDescription,
      notes: r.notes,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
      dueDate: r.dueDate,
      status: RepairStatus.fromString(r.status),
      laborCost: r.laborCost,
      operationType: OperationTypeX.fromString(r.operationType),
      oilType: r.oilType,
      oilQuantity: r.oilQuantity,
      oilPrice: r.oilPrice,
      parts: parts,
      payments: payments,
    );
  }

  @override
  Stream<List<RepairModel>> watchAll() {
    final repairsStream = _db.select(_db.repairs).watch();
    final customersStream = _db.select(_db.customers).watch();
    final partsStream = _db.select(_db.repairParts).join([
      leftOuterJoin(
        _db.inventory,
        _db.inventory.id.equalsExp(_db.repairParts.partId),
      ),
    ]).watch();
    final paymentsStream = _db.select(_db.payments).watch();

    return Rx.combineLatest4(
      repairsStream,
      customersStream,
      partsStream,
      paymentsStream,
      (
        List<Repair> repairs,
        List<Customer> customers,
        List<TypedResult> rawParts,
        List<Payment> payments,
      ) {
        final customerMap = {for (final c in customers) c.id: c};
        final partsMap = <int, List<RepairPartModel>>{};
        for (final row in rawParts) {
          final rp = row.readTable(_db.repairParts);
          final inv = row.readTableOrNull(_db.inventory);
          final entity = RepairPartModel(
            id: rp.id,
            repairId: rp.repairId,
            part: inv != null ? _mapInventory(inv) : null,
            partName: rp.partName,
            quantity: rp.quantity,
            unitPrice: rp.unitPrice,
          );
          partsMap.putIfAbsent(rp.repairId, () => []).add(entity);
        }
        final paymentsMap = <int, List<PaymentModel>>{};
        for (final p in payments) {
          if (p.repairId == null) continue;
          final entity = PaymentModel(
            id: p.id,
            customerId: p.customerId,
            repairId: p.repairId,
            amount: p.amount,
            paymentDate: p.paymentDate,
            notes: p.notes,
          );
          paymentsMap.putIfAbsent(p.repairId!, () => []).add(entity);
        }
        return repairs
            .map((r) {
              final c = customerMap[r.customerId];
              if (c == null) return null;
              return _mapRepair(
                r,
                c,
                partsMap[r.id] ?? [],
                paymentsMap[r.id] ?? [],
              );
            })
            .whereType<RepairModel>()
            .toList();
      },
    );
  }

  @override
  Stream<RepairModel?> watchById(int id) {
    return watchAll().map(
      (repairs) => repairs.where((r) => r.id == id).firstOrNull,
    );
  }

  @override
  Future<RepairModel?> getById(int id) async {
    final stream = watchById(id);
    return stream.first;
  }

  @override
  Future<int> add(RepairParams params) async {
    final id = await _db
        .into(_db.repairs)
        .insert(
          RepairsCompanion(
            customerId: Value(params.customerId),
            bikeModel: Value(params.bikeModel),
            bikePlate: Value(params.bikePlate),
            problemDescription: Value(params.problemDescription),
            notes: Value(params.notes),
            createdAt: Value(params.createdAt ?? DateTime.now()),
            updatedAt: Value(params.updatedAt),
            dueDate: Value(params.dueDate),
            status: Value(params.status.toDbString()),
            laborCost: Value(params.laborCost),
            operationType: Value(params.operationType.name),
            oilType: Value(params.oilType),
            oilQuantity: Value(params.oilQuantity),
            oilPrice: Value(params.oilPrice),
            remainingAmount: Value(
              params.laborCost +
                  ((params.oilQuantity ?? 0) * (params.oilPrice ?? 0)),
            ),
            totalCost: Value(
              params.laborCost +
                  ((params.oilQuantity ?? 0) * (params.oilPrice ?? 0)),
            ),
          ),
        );
    await _widgetSyncService?.syncWidget();
    return id;
  }

  @override
  Future<int> createRepairWithDetails(
    RepairParams repair,
    List<AddRepairPartParams> parts,
    double initialPayment,
  ) async {
    final repairId = await _db.transaction(() async {
      final repairId = await add(repair);

      for (final partParams in parts) {
        final part = await (_db.select(
          _db.inventory,
        )..where((t) => t.id.equals(partParams.partId))).getSingleOrNull();
        if (part == null) throw Exception('Part not found');
        if (part.quantity < partParams.quantity)
          throw Exception('Not enough stock for part ${part.name}');

        // Use the injected InventoryLocalDataSource within the same transaction zone!
        await _inventoryLocalDataSource.deductStock(
          partParams.partId,
          partParams.quantity,
        );

        final addedCost = partParams.quantity * partParams.unitPrice;
        await _db
            .into(_db.repairParts)
            .insert(
              RepairPartsCompanion(
                repairId: Value(repairId),
                partId: Value(partParams.partId),
                partName: Value(part.name),
                quantity: Value(partParams.quantity),
                unitPrice: Value(partParams.unitPrice),
              ),
            );

        final r = await (_db.select(
          _db.repairs,
        )..where((t) => t.id.equals(repairId))).getSingle();
        await _db
            .update(_db.repairs)
            .replace(
              r.copyWith(
                totalCost: r.totalCost + addedCost,
                remainingAmount: r.remainingAmount + addedCost,
              ),
            );
      }

      if (initialPayment > 0) {
        await addPayment(
          repairId,
          repair.customerId,
          initialPayment,
          'Initial payment',
        );
      }

      return repairId;
    });
    await _widgetSyncService?.syncWidget();
    return repairId;
  }

  @override
  Future<bool> updateItem(int id, RepairParams params) async {
    final res = await _db.transaction(() async {
      final existing = await (_db.select(
        _db.repairs,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null) return false;

      final oldOilCost = (existing.oilQuantity ?? 0) * (existing.oilPrice ?? 0);
      final newOilCost = (params.oilQuantity ?? 0) * (params.oilPrice ?? 0);
      final diff =
          (params.laborCost - existing.laborCost) + (newOilCost - oldOilCost);
      final newTotal = existing.totalCost + diff;
      final newRemaining = existing.remainingAmount + diff;

      await _db
          .update(_db.repairs)
          .replace(
            existing.copyWith(
              customerId: params.customerId,
              bikeModel: params.bikeModel,
              bikePlate: Value(params.bikePlate),
              problemDescription: params.problemDescription,
              notes: Value(params.notes),
              createdAt: params.createdAt ?? existing.createdAt,
              updatedAt: Value(params.updatedAt),
              dueDate: Value(params.dueDate),
              status: params.status.toDbString(),
              laborCost: params.laborCost,
              operationType: Value(params.operationType.name),
              oilType: Value(params.oilType),
              oilQuantity: Value(params.oilQuantity),
              oilPrice: Value(params.oilPrice),
              totalCost: newTotal,
              remainingAmount: newRemaining,
            ),
          );
      return true;
    });
    if (res) {
      await _widgetSyncService?.syncWidget();
    }
    return res;
  }

  @override
  Future<void> addPart(
    int repairId,
    int partId,
    int quantity,
    double unitPrice,
  ) async {
    await _db.transaction(() async {
      final repair = await (_db.select(
        _db.repairs,
      )..where((t) => t.id.equals(repairId))).getSingleOrNull();
      if (repair == null) throw Exception('Repair not found');

      final part = await (_db.select(
        _db.inventory,
      )..where((t) => t.id.equals(partId))).getSingleOrNull();
      if (part == null) throw Exception('Part not found');
      if (part.quantity < quantity) throw Exception('Not enough stock');

      await _inventoryLocalDataSource.deductStock(partId, quantity);

      final addedCost = quantity * unitPrice;
      await _db
          .into(_db.repairParts)
          .insert(
            RepairPartsCompanion(
              repairId: Value(repairId),
              partId: Value(partId),
              partName: Value(part.name),
              quantity: Value(quantity),
              unitPrice: Value(unitPrice),
            ),
          );

      await _db
          .update(_db.repairs)
          .replace(
            repair.copyWith(
              totalCost: repair.totalCost + addedCost,
              remainingAmount: repair.remainingAmount + addedCost,
            ),
          );
    });
    await _widgetSyncService?.syncWidget();
  }

  @override
  Future<void> removePart(int repairPartId) async {
    await _db.transaction(() async {
      final rp = await (_db.select(
        _db.repairParts,
      )..where((t) => t.id.equals(repairPartId))).getSingleOrNull();
      if (rp == null) return;

      final repair = await (_db.select(
        _db.repairs,
      )..where((t) => t.id.equals(rp.repairId))).getSingleOrNull();
      if (repair != null) {
        final deductedCost = rp.quantity * rp.unitPrice;
        await _db
            .update(_db.repairs)
            .replace(
              repair.copyWith(
                totalCost: repair.totalCost - deductedCost,
                remainingAmount: repair.remainingAmount - deductedCost,
              ),
            );
      }

      if (rp.partId != null) {
        final part = await (_db.select(
          _db.inventory,
        )..where((t) => t.id.equals(rp.partId!))).getSingleOrNull();
        if (part != null) {
          final newQty = (part.quantity + rp.quantity).clamp(
            0,
            AppConstants.maxStockQuantity,
          );
          await _db
              .update(_db.inventory)
              .replace(part.copyWith(quantity: newQty));
        }
      }

      await (_db.delete(
        _db.repairParts,
      )..where((t) => t.id.equals(repairPartId))).go();
    });
    await _widgetSyncService?.syncWidget();
  }

  @override
  Future<void> addPayment(
    int repairId,
    int customerId,
    double amount,
    String? notes,
  ) async {
    if (amount <= 0) return;
    await _db.transaction(() async {
      final repair = await (_db.select(
        _db.repairs,
      )..where((t) => t.id.equals(repairId))).getSingleOrNull();
      if (repair == null) return;

      await _db
          .into(_db.payments)
          .insert(
            PaymentsCompanion(
              customerId: Value(customerId),
              repairId: Value(repairId),
              amount: Value(amount),
              paymentDate: Value(DateTime.now()),
              notes: Value(notes),
            ),
          );

      final newPaid = repair.paidAmount + amount;
      final newRemaining = (repair.totalCost - newPaid).clamp(0.0, 999999.0);

      await _db
          .update(_db.repairs)
          .replace(
            repair.copyWith(paidAmount: newPaid, remainingAmount: newRemaining),
          );
    });
    await _widgetSyncService?.syncWidget();
  }

  @override
  Future<void> deleteItem(int id) async {
    await _db.transaction(() async {
      final parts = await (_db.select(
        _db.repairParts,
      )..where((t) => t.repairId.equals(id))).get();
      for (final p in parts) {
        if (p.partId != null) {
          final part = await (_db.select(
            _db.inventory,
          )..where((t) => t.id.equals(p.partId!))).getSingleOrNull();
          if (part != null) {
            final newQty = (part.quantity + p.quantity).clamp(
              0,
              AppConstants.maxStockQuantity,
            );
            await _db
                .update(_db.inventory)
                .replace(part.copyWith(quantity: newQty));
          }
        }
      }

      await (_db.delete(
        _db.payments,
      )..where((t) => t.repairId.equals(id))).go();
      await (_db.delete(
        _db.repairParts,
      )..where((t) => t.repairId.equals(id))).go();
      await (_db.delete(_db.repairs)..where((t) => t.id.equals(id))).go();
    });
    await _widgetSyncService?.syncWidget();
  }

  @override
  Future<List<RepairModel>> getRepairsByCustomer(int customerId) async {
    final repairs = await (_db.select(
      _db.repairs,
    )..where((t) => t.customerId.equals(customerId))).get();
    if (repairs.isEmpty) return [];

    final c = await (_db.select(
      _db.customers,
    )..where((t) => t.id.equals(customerId))).getSingle();

    final repairIds = repairs.map((r) => r.id).toList();

    final rawParts =
        await (_db.select(
          _db.repairParts,
        )..where((t) => t.repairId.isIn(repairIds))).join([
          leftOuterJoin(
            _db.inventory,
            _db.inventory.id.equalsExp(_db.repairParts.partId),
          ),
        ]).get();

    final payments = await (_db.select(
      _db.payments,
    )..where((t) => t.repairId.isIn(repairIds))).get();

    final partsMap = <int, List<RepairPartModel>>{};
    for (final row in rawParts) {
      final rp = row.readTable(_db.repairParts);
      final inv = row.readTableOrNull(_db.inventory);
      final entity = RepairPartModel(
        id: rp.id,
        repairId: rp.repairId,
        part: inv != null ? _mapInventory(inv) : null,
        partName: rp.partName,
        quantity: rp.quantity,
        unitPrice: rp.unitPrice,
      );
      partsMap.putIfAbsent(rp.repairId, () => []).add(entity);
    }

    final paymentsMap = <int, List<PaymentModel>>{};
    for (final p in payments) {
      if (p.repairId == null) continue;
      final entity = PaymentModel(
        id: p.id,
        customerId: p.customerId,
        repairId: p.repairId,
        amount: p.amount,
        paymentDate: p.paymentDate,
        notes: p.notes,
      );
      paymentsMap.putIfAbsent(p.repairId!, () => []).add(entity);
    }

    return repairs.map((r) {
      return _mapRepair(r, c, partsMap[r.id] ?? [], paymentsMap[r.id] ?? []);
    }).toList();
  }
}
