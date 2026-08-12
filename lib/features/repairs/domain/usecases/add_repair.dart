import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class AddRepair implements UseCase<int, RepairParams> {
  AddRepair(this._repository);
  final RepairRepository _repository;

  @override
  Future<Either<Failure, int>> call(RepairParams params) =>
      _repository.add(params);
}
