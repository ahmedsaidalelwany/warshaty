import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/inventory/domain/entities/inventory_item.dart';
import 'package:warshaty/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:warshaty/features/inventory/presentation/cubit/inventory_state.dart';

class FakeGetInventoryItems implements GetInventoryItems {
  final StreamController<Either<Failure, List<InventoryItemEntity>>>
  controller = StreamController.broadcast();

  @override
  Stream<Either<Failure, List<InventoryItemEntity>>> call(NoParams params) {
    return controller.stream;
  }
}

class FakeSearchInventory implements SearchInventory {
  bool shouldFail = false;
  List<InventoryItemEntity> items = [];

  @override
  Future<Either<Failure, List<InventoryItemEntity>>> call(String params) async {
    if (shouldFail) return const Left(DatabaseFailure('Search Failed'));
    return Right(items);
  }
}

class FakeAddInventoryItem implements AddInventoryItem {
  bool shouldFail = false;

  @override
  Future<Either<Failure, int>> call(InventoryItemParams params) async {
    if (shouldFail) return const Left(DatabaseFailure('Add Failed'));
    return const Right(1);
  }
}

class FakeUpdateInventoryItem implements UpdateInventoryItem {
  bool shouldFail = false;

  @override
  Future<Either<Failure, bool>> call(UpdateInventoryItemParams params) async {
    if (shouldFail) return const Left(DatabaseFailure('Update Failed'));
    return const Right(true);
  }
}

class FakeDeleteInventoryItem implements DeleteInventoryItem {
  bool shouldFail = false;

  @override
  Future<Either<Failure, void>> call(int params) async {
    if (shouldFail) return const Left(DatabaseFailure('Delete Failed'));
    return const Right(null);
  }
}

void main() {
  group('InventoryCubit', () {
    late FakeGetInventoryItems getInventoryItems;
    late FakeSearchInventory searchInventory;
    late FakeAddInventoryItem addInventoryItem;
    late FakeUpdateInventoryItem updateInventoryItem;
    late FakeDeleteInventoryItem deleteInventoryItem;
    late InventoryCubit cubit;

    setUp(() {
      getInventoryItems = FakeGetInventoryItems();
      searchInventory = FakeSearchInventory();
      addInventoryItem = FakeAddInventoryItem();
      updateInventoryItem = FakeUpdateInventoryItem();
      deleteInventoryItem = FakeDeleteInventoryItem();
      cubit = InventoryCubit(
        getInventoryItems: getInventoryItems,
        searchInventory: searchInventory,
        addInventoryItem: addInventoryItem,
        updateInventoryItem: updateInventoryItem,
        deleteInventoryItem: deleteInventoryItem,
      );
    });

    tearDown(() {
      cubit.close();
      getInventoryItems.controller.close();
    });

    test('initial state is InventoryLoading', () {
      expect(cubit.state, isA<InventoryLoading>());
    });

    test('emits InventoryLoaded when getInventoryItems emits data', () async {
      final items = [
        InventoryItemEntity(
          id: 1,
          name: 'Engine Oil',
          quantity: 10,
          minQuantity: 5,
          purchasePrice: 15,
          sellingPrice: 20,
          createdAt: DateTime.now(),
        ),
      ];

      final states = <InventoryState>[];
      final subscription = cubit.stream.listen(states.add);

      getInventoryItems.controller.add(Right(items));

      await Future<void>.delayed(Duration.zero);

      expect(states.length, 1);
      expect(states.first, isA<InventoryLoaded>());
      expect((states.first as InventoryLoaded).items, items);

      await subscription.cancel();
    });

    test('search emits Loading then Loaded with search results', () async {
      final items = [
        InventoryItemEntity(
          id: 1,
          name: 'Search Result',
          quantity: 10,
          minQuantity: 5,
          purchasePrice: 15,
          sellingPrice: 20,
          createdAt: DateTime.now(),
        ),
      ];
      searchInventory.items = items;

      final states = <InventoryState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.search('Query');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      // The first state was Loading (constructor). Calling search() emits Loading again.
      // Then it emits Loaded.
      expect(states.last, isA<InventoryLoaded>());
      final loaded = states.last as InventoryLoaded;
      expect(loaded.isSearchActive, true);
      expect(loaded.items, items);

      await subscription.cancel();
    });

    test('add item emits OperationSuccess then re-loads inventory', () async {
      final states = <InventoryState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.add(
        const InventoryItemParams(
          name: 'New Item',
          quantity: 10,
          minQuantity: 5,
          purchasePrice: 10,
          sellingPrice: 15,
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(states.any((s) => s is InventoryOperationSuccess), true);
      expect(
        states.last,
        isA<InventoryLoading>(),
      ); // Because loadInventory is called after success

      await subscription.cancel();
    });
  });
}
