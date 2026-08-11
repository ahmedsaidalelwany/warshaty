import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';

class GetInventoryItems implements StreamUseCase<List<InventoryItemEntity>, NoParams> {
  GetInventoryItems(this._repository);
  final InventoryRepository _repository;

  @override
  Stream<Either<Failure, List<InventoryItemEntity>>> call(NoParams params) => _repository.watchAll();
}

class SearchInventory implements UseCase<List<InventoryItemEntity>, String> {
  SearchInventory(this._repository);
  final InventoryRepository _repository;

  @override
  Future<Either<Failure, List<InventoryItemEntity>>> call(String query) => _repository.search(query);
}

class AddInventoryItem implements UseCase<int, InventoryItemParams> {
  AddInventoryItem(this._repository);
  final InventoryRepository _repository;

  @override
  Future<Either<Failure, int>> call(InventoryItemParams params) => _repository.add(params);
}

class UpdateInventoryItemParams {
  UpdateInventoryItemParams({required this.id, required this.params});
  final int id;
  final InventoryItemParams params;
}

class UpdateInventoryItem implements UseCase<bool, UpdateInventoryItemParams> {
  UpdateInventoryItem(this._repository);
  final InventoryRepository _repository;

  @override
  Future<Either<Failure, bool>> call(UpdateInventoryItemParams params) => _repository.update(params.id, params.params);
}

class DeleteInventoryItem implements UseCase<void, int> {
  DeleteInventoryItem(this._repository);
  final InventoryRepository _repository;

  @override
  Future<Either<Failure, void>> call(int id) => _repository.delete(id);
}
