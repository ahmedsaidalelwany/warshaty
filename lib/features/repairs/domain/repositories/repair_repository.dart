import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';

abstract class RepairRepository {
  /// Watches all repairs, including their associated customer, parts, and payments.
  Stream<Either<Failure, List<RepairEntity>>> watchAll();

  /// Watches a single repair by [id].
  Stream<Either<Failure, RepairEntity?>> watchById(int id);

  /// Retrieves a single repair by [id].
  Future<Either<Failure, RepairEntity?>> getById(int id);

  /// Creates a new repair work order with parts and initial payment in a single transaction.
  Future<Either<Failure, int>> createRepairWithDetails(
    RepairParams repair,
    List<AddRepairPartParams> parts,
    double initialPayment,
  );

  /// Creates a new repair work order. Returns the generated ID.
  Future<Either<Failure, int>> add(RepairParams params);

  /// Updates an existing repair.
  Future<Either<Failure, bool>> update(int id, RepairParams params);

  /// Adds a part to a repair and deducts it from inventory stock.
  Future<Either<Failure, void>> addPart(
    int repairId,
    int partId,
    int quantity,
    double unitPrice,
  );

  /// Removes a part from a repair and restores it to inventory stock.
  Future<Either<Failure, void>> removePart(int repairPartId);

  /// Adds a payment to a repair.
  Future<Either<Failure, void>> addPayment(
    int repairId,
    int customerId,
    double amount,
    String? notes,
  );

  /// Deletes a repair and cleans up associated parts/payments (restoring inventory).
  Future<Either<Failure, void>> delete(int id);

  /// Gets all repairs for a given customer.
  Future<Either<Failure, List<RepairEntity>>> getRepairsByCustomer(
    int customerId,
  );
}
