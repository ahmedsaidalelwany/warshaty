import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class GetRepairsByCustomer implements UseCase<List<RepairEntity>, int> {
  GetRepairsByCustomer(this._repository);
  final RepairRepository _repository;

  @override
  Future<Either<Failure, List<RepairEntity>>> call(int customerId) =>
      _repository.getRepairsByCustomer(customerId);
}
