import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class DeleteRepair implements UseCase<void, int> {
  DeleteRepair(this._repository);
  final RepairRepository _repository;

  @override
  Future<Either<Failure, void>> call(int id) => _repository.delete(id);
}
