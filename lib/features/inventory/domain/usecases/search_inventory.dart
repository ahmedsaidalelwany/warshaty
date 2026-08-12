import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';

class SearchInventory implements UseCase<List<InventoryItemEntity>, String> {
  SearchInventory(this._repository);
  final InventoryRepository _repository;

  @override
  Future<Either<Failure, List<InventoryItemEntity>>> call(String query) =>
      _repository.search(query);
}
