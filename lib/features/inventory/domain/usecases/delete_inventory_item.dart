import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';

class DeleteInventoryItem implements UseCase<void, int> {
  DeleteInventoryItem(this._repository);
  final InventoryRepository _repository;

  @override
  Future<Either<Failure, void>> call(int id) => _repository.delete(id);
}
