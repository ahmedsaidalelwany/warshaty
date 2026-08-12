import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class RemoveRepairPart implements UseCase<void, int> {
  RemoveRepairPart(this._repository);
  final RepairRepository _repository;

  @override
  Future<Either<Failure, void>> call(int repairPartId) =>
      _repository.removePart(repairPartId);
}
