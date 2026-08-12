import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';

class GetInventoryItems
    implements StreamUseCase<List<InventoryItemEntity>, NoParams> {
  GetInventoryItems(this._repository);
  final InventoryRepository _repository;

  @override
  Stream<Either<Failure, List<InventoryItemEntity>>> call(NoParams params) =>
      _repository.watchAll();
}
