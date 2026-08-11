import 'package:dartz/dartz.dart';
import 'package:drift/drift.dart';
import 'package:rxdart/rxdart.dart';
import 'package:warshaty/core/constants/app_constants.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class RepairRepositoryImpl implements RepairRepository {
  final AppDatabase _db;

  RepairRepositoryImpl(this._db);

  // ─── Mappers ─────────────────────────────────────────────────

  RepairCustomerInfo _mapCustomer(Customer c) {
    return RepairCustomerInfo(
      id: c.id,
      name: c.name,
      phone: c.phone,
    );
  }

  RepairPartInfo _mapInventory(InventoryData i) {
    return RepairPartInfo(
      id: i.id,
      name: i.name,
      partNumber: i.partNumber,
    );
  }

  RepairEntity _mapRepair(
    Repair r,
    Customer c,
    List<RepairPartEntity> parts,
    List<PaymentEntity> payments,
  ) {
    return RepairEntity(
      id: r.id,
      customer: _mapCustomer(c),
      bikeModel: r.bikeModel,
      bikePlate: r.bikePlate,
      problemDescription: r.problemDescription,
      notes: r.notes,
      createdAt: r.createdAt,
      updatedAt: r.updatedAt,
      status: RepairStatus.fromString(r.status),
      laborCost: r.laborCost,
      parts: parts,
      payments: payments,
    );
  }

  // ─── Read Operations ─────────────────────────────────────────

  @override
  Stream<Either<Failure, List<RepairEntity>>> watchAll() {
    final repairsStream = _db.select(_db.repairs).watch();
    final customersStream = _db.select(_db.customers).watch();
    final partsStream = (_db.select(_db.repairParts).join([
      leftOuterJoin(_db.inventory, _db.inventory.id.equalsExp(_db.repairParts.partId)),
    ])).watch();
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
        final customerMap = {for (var c in customers) c.id: c};
        
        // Group parts by repairId
        final partsMap = <int, List<RepairPartEntity>>{};
        for (final row in rawParts) {
          final rp = row.readTable(_db.repairParts);
          final inv = row.readTableOrNull(_db.inventory);
          final entity = RepairPartEntity(
            id: rp.id,
            repairId: rp.repairId,
            part: inv != null ? _mapInventory(inv) : null,
            partName: rp.partName,
            quantity: rp.quantity,
            unitPrice: rp.unitPrice,
          );
          partsMap.putIfAbsent(rp.repairId, () => []).add(entity);
        }

        // Group payments by repairId
        final paymentsMap = <int, List<PaymentEntity>>{};
        for (final p in payments) {
          if (p.repairId == null) continue;
          final entity = PaymentEntity(
            id: p.id,
            customerId: p.customerId,
            repairId: p.repairId,
            amount: p.amount,
            paymentDate: p.paymentDate,
            notes: p.notes,
          );
          paymentsMap.putIfAbsent(p.repairId!, () => []).add(entity);
        }

        final entities = repairs.map((r) {
          final c = customerMap[r.customerId];
          if (c == null) return null; // Corrupted data
          return _mapRepair(
            r,
            c,
            partsMap[r.id] ?? [],
            paymentsMap[r.id] ?? [],
          );
        }).whereType<RepairEntity>().toList();

        return Right<Failure, List<RepairEntity>>(entities);
      },
    ).handleError((Object e) => Left<Failure, List<RepairEntity>>(DatabaseFailure(e.toString())));
  }

  @override
  Stream<Either<Failure, RepairEntity?>> watchById(int id) {
    return watchAll().map((either) {
      return either.fold(
        (failure) => Left<Failure, RepairEntity?>(failure),
        (repairs) => Right<Failure, RepairEntity?>(repairs.where((r) => r.id == id).firstOrNull),
      );
    });
  }

  @override
  Future<Either<Failure, RepairEntity?>> getById(int id) async {
    try {
      final stream = watchById(id);
      return await stream.first;
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  // ─── Write Operations ────────────────────────────────────────

  @override
  Future<Either<Failure, int>> add(RepairParams params) async {
    try {
      final id = await _db.into(_db.repairs).insert(RepairsCompanion(
        customerId: Value(params.customerId),
        bikeModel: Value(params.bikeModel),
        bikePlate: Value(params.bikePlate),
        problemDescription: Value(params.problemDescription),
        notes: Value(params.notes),
        createdAt: Value(params.createdAt ?? DateTime.now()),
        updatedAt: Value(params.updatedAt),
        status: Value(params.status.toDbString()),
        laborCost: Value(params.laborCost),
        remainingAmount: Value(params.laborCost), 
        totalCost: Value(params.laborCost),
      ));
      return Right(id);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> update(int id, RepairParams params) async {
    try {
      final result = await _db.transaction(() async {
        final existing = await (_db.select(_db.repairs)..where((t) => t.id.equals(id))).getSingleOrNull();
        if (existing == null) return false;

        final laborDiff = params.laborCost - existing.laborCost;
        final newTotal = existing.totalCost + laborDiff;
        final newRemaining = existing.remainingAmount + laborDiff;

        await _db.update(_db.repairs).replace(existing.copyWith(
          customerId: params.customerId,
          bikeModel: params.bikeModel,
          bikePlate: Value(params.bikePlate),
          problemDescription: params.problemDescription,
          notes: Value(params.notes),
          createdAt: params.createdAt ?? existing.createdAt,
          updatedAt: Value(params.updatedAt),
          status: params.status.toDbString(),
          laborCost: params.laborCost,
          totalCost: newTotal,
          remainingAmount: newRemaining,
        ));
        return true;
      });
      return Right(result);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addPart(int repairId, int partId, int quantity, double unitPrice) async {
    try {
      await _db.transaction(() async {
        final repair = await (_db.select(_db.repairs)..where((t) => t.id.equals(repairId))).getSingleOrNull();
        final part = await (_db.select(_db.inventory)..where((t) => t.id.equals(partId))).getSingleOrNull();
        
        if (repair == null || part == null) throw Exception("Repair or part not found");
        if (part.quantity < quantity) throw Exception("Not enough stock");

        final newQty = part.quantity - quantity;
        await _db.update(_db.inventory).replace(part.copyWith(quantity: newQty));

        final addedCost = quantity * unitPrice;
        await _db.into(_db.repairParts).insert(RepairPartsCompanion(
          repairId: Value(repairId),
          partId: Value(partId),
          partName: Value(part.name),
          quantity: Value(quantity),
          unitPrice: Value(unitPrice),
        ));

        await _db.update(_db.repairs).replace(repair.copyWith(
          totalCost: repair.totalCost + addedCost,
          remainingAmount: repair.remainingAmount + addedCost,
        ));
      });
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removePart(int repairPartId) async {
    try {
      await _db.transaction(() async {
        final rp = await (_db.select(_db.repairParts)..where((t) => t.id.equals(repairPartId))).getSingleOrNull();
        if (rp == null) return;

        final repair = await (_db.select(_db.repairs)..where((t) => t.id.equals(rp.repairId))).getSingleOrNull();
        if (repair != null) {
          final deductedCost = rp.quantity * rp.unitPrice;
          await _db.update(_db.repairs).replace(repair.copyWith(
            totalCost: repair.totalCost - deductedCost,
            remainingAmount: repair.remainingAmount - deductedCost,
          ));
        }

        if (rp.partId != null) {
          final part = await (_db.select(_db.inventory)..where((t) => t.id.equals(rp.partId!))).getSingleOrNull();
          if (part != null) {
            final newQty = (part.quantity + rp.quantity).clamp(0, AppConstants.maxStockQuantity);
            await _db.update(_db.inventory).replace(part.copyWith(quantity: newQty));
          }
        }

        await (_db.delete(_db.repairParts)..where((t) => t.id.equals(repairPartId))).go();
      });
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addPayment(int repairId, int customerId, double amount, String? notes) async {
    try {
      if (amount <= 0) return const Right(null);
      await _db.transaction(() async {
        final repair = await (_db.select(_db.repairs)..where((t) => t.id.equals(repairId))).getSingleOrNull();
        if (repair == null) return;

        await _db.into(_db.payments).insert(PaymentsCompanion(
          customerId: Value(customerId),
          repairId: Value(repairId),
          amount: Value(amount),
          paymentDate: Value(DateTime.now()),
          notes: Value(notes),
        ));

        final newPaid = repair.paidAmount + amount;
        final newRemaining = (repair.totalCost - newPaid).clamp(0.0, 999999.0);

        await _db.update(_db.repairs).replace(repair.copyWith(
          paidAmount: newPaid,
          remainingAmount: newRemaining,
        ));
      });
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    try {
      await _db.transaction(() async {
        final parts = await (_db.select(_db.repairParts)..where((t) => t.repairId.equals(id))).get();
        for (final p in parts) {
          if (p.partId != null) {
            final part = await (_db.select(_db.inventory)..where((t) => t.id.equals(p.partId!))).getSingleOrNull();
            if (part != null) {
              final newQty = (part.quantity + p.quantity).clamp(0, AppConstants.maxStockQuantity);
              await _db.update(_db.inventory).replace(part.copyWith(quantity: newQty));
            }
          }
        }

        await (_db.delete(_db.payments)..where((t) => t.repairId.equals(id))).go();
        await (_db.delete(_db.repairParts)..where((t) => t.repairId.equals(id))).go();
        await (_db.delete(_db.repairs)..where((t) => t.id.equals(id))).go();
      });
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
