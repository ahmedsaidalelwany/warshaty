import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:warshaty/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:warshaty/features/inventory/domain/usecases/find_inventory_item_by_barcode.dart';

class FakeInventoryRepository implements InventoryRepository {
  bool shouldFail = false;
  InventoryItemParams? lastAddedParams;

  @override
  Future<Either<Failure, int>> add(InventoryItemParams params) async {
    if (shouldFail) return const Left(DatabaseFailure('Add failed'));
    lastAddedParams = params;
    return const Right(1);
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    if (shouldFail) return const Left(DatabaseFailure('Delete failed'));
    return const Right(null);
  }

  @override
  Future<Either<Failure, List<InventoryItemEntity>>> search(String query) async {
    if (shouldFail) return const Left(DatabaseFailure('Search failed'));
    return const Right([]);
  }

  @override
  Future<Either<Failure, bool>> update(int id, InventoryItemParams params) async {
    if (shouldFail) return const Left(DatabaseFailure('Update failed'));
    return const Right(true);
  }

  @override
  Stream<Either<Failure, List<InventoryItemEntity>>> watchAll() {
    if (shouldFail) return Stream.value(const Left(DatabaseFailure('Watch all failed')));
    return Stream.value(const Right([]));
  }

  @override
  Future<Either<Failure, bool>> deductStock(int id, int amount) async {
    if (shouldFail) return const Left(DatabaseFailure('Deduct stock failed'));
    return const Right(true);
  }

  @override
  Future<Either<Failure, InventoryItemEntity?>> getById(int id) async {
    if (shouldFail) return const Left(DatabaseFailure('Get by id failed'));
    return const Right(null);
  }

  @override
  Future<Either<Failure, InventoryItemEntity?>> getByBarcode(String barcode) async {
    if (shouldFail) return const Left(DatabaseFailure('Get by barcode failed'));
    return const Right(null);
  }

  @override
  Stream<Either<Failure, InventoryItemEntity?>> watchById(int id) {
    if (shouldFail) return Stream.value(const Left(DatabaseFailure('Watch by id failed')));
    return Stream.value(const Right(null));
  }
}

void main() {
  group('Inventory UseCases', () {
    late FakeInventoryRepository repository;

    setUp(() {
      repository = FakeInventoryRepository();
    });

    const defaultParams = InventoryItemParams(
      name: 'Brake Pads',
      quantity: 10,
      minQuantity: 2,
      purchasePrice: 20,
      sellingPrice: 35,
    );

    test('AddInventoryItem forwards to repository on success', () async {
      final usecase = AddInventoryItem(repository);
      final result = await usecase(defaultParams);

      expect(result.isRight(), true);
      expect(repository.lastAddedParams?.name, 'Brake Pads');
    });

    test('AddInventoryItem returns Failure when repository fails', () async {
      repository.shouldFail = true;
      final usecase = AddInventoryItem(repository);
      final result = await usecase(defaultParams);

      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<DatabaseFailure>()),
        (r) => fail('Should be left'),
      );
    });

    test('SearchInventory forwards query to repository', () async {
      final usecase = SearchInventory(repository);
      final result = await usecase('Oil');

      expect(result.isRight(), true);
      result.fold(
        (l) => fail('Should be right'),
        (r) => expect(r, isEmpty),
      );
    });

    test('FindInventoryItemByBarcode handles success and empty barcode', () async {
      final usecase = FindInventoryItemByBarcode(repository);
      
      final emptyResult = await usecase('   ');
      expect(emptyResult.isLeft(), true);
      emptyResult.fold(
        (l) => expect(l, isA<ValidationFailure>()),
        (r) => fail('Should be left'),
      );

      final validResult = await usecase('123456');
      expect(validResult.isRight(), true);
    });
  });
}
