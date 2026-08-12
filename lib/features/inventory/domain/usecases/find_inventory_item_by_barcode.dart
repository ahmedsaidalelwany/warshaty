import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';

class FindInventoryItemByBarcode {
  const FindInventoryItemByBarcode(this.repository);

  final InventoryRepository repository;

  Future<Either<Failure, InventoryItemEntity?>> call(String barcode) {
    if (barcode.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Barcode cannot be empty')),
      );
    }
    return repository.getByBarcode(barcode.trim());
  }
}
