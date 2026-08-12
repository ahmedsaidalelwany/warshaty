import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class GetRepairs implements StreamUseCase<List<RepairEntity>, NoParams> {
  GetRepairs(this._repository);
  final RepairRepository _repository;

  @override
  Stream<Either<Failure, List<RepairEntity>>> call(NoParams params) =>
      _repository.watchAll();
}
