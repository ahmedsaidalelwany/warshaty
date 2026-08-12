import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';
import 'package:warshaty/features/repairs/presentation/cubit/repairs_cubit.dart';
import 'package:warshaty/features/repairs/presentation/cubit/repairs_state.dart';

class FakeGetRepairs implements GetRepairs {
  final StreamController<Either<Failure, List<RepairEntity>>> controller =
      StreamController.broadcast();

  @override
  Stream<Either<Failure, List<RepairEntity>>> call(NoParams params) {
    return controller.stream;
  }
}

class FakeDeleteRepair implements DeleteRepair {
  bool shouldFail = false;

  @override
  Future<Either<Failure, void>> call(int params) async {
    if (shouldFail) return const Left(DatabaseFailure('Delete Failed'));
    return const Right(null);
  }
}

void main() {
  group('RepairsCubit', () {
    late FakeGetRepairs getRepairs;
    late FakeDeleteRepair deleteRepair;
    late RepairsCubit cubit;

    setUp(() {
      getRepairs = FakeGetRepairs();
      deleteRepair = FakeDeleteRepair();
      cubit = RepairsCubit(getRepairs: getRepairs, deleteRepair: deleteRepair);
    });

    tearDown(() {
      cubit.close();
      getRepairs.controller.close();
    });

    test('initial state is RepairsLoading', () {
      // The constructor calls loadRepairs which emits RepairsLoading
      expect(cubit.state, isA<RepairsLoading>());
    });

    test('emits RepairsLoaded when usecase emits data', () async {
      final repairs = [
        RepairEntity(
          id: 1,
          customer: const RepairCustomerInfo(
            id: 1,
            name: 'Ahmed',
            phone: '010',
          ),
          bikeModel: 'Yamaha',
          problemDescription: 'Fix',
          createdAt: DateTime.now(),
          status: RepairStatus.pending,
          laborCost: 10,
        ),
      ];

      // Use a future to wait for the stream to process
      final states = <RepairsState>[];
      final subscription = cubit.stream.listen(states.add);

      getRepairs.controller.add(Right(repairs));

      // Wait a tick for the stream to propagate
      await Future<void>.delayed(Duration.zero);

      expect(states.length, 1);
      expect(states.first, isA<RepairsLoaded>());
      expect((states.first as RepairsLoaded).repairs, repairs);

      await subscription.cancel();
    });

    test('emits RepairsError when usecase emits failure', () async {
      final states = <RepairsState>[];
      final subscription = cubit.stream.listen(states.add);

      getRepairs.controller.add(const Left(DatabaseFailure('DB Error')));

      await Future<void>.delayed(Duration.zero);

      expect(states.length, 1);
      expect(states.first, isA<RepairsError>());
      expect((states.first as RepairsError).message, 'DB Error');

      await subscription.cancel();
    });

    test('search filters loaded repairs locally', () async {
      final repairs = [
        RepairEntity(
          id: 1,
          customer: const RepairCustomerInfo(
            id: 1,
            name: 'Ahmed',
            phone: '010',
          ),
          bikeModel: 'Yamaha',
          problemDescription: 'Fix',
          createdAt: DateTime.now(),
          status: RepairStatus.pending,
          laborCost: 10,
        ),
        RepairEntity(
          id: 2,
          customer: const RepairCustomerInfo(id: 2, name: 'Sami', phone: '011'),
          bikeModel: 'Honda',
          problemDescription: 'Fix',
          createdAt: DateTime.now(),
          status: RepairStatus.completed,
          laborCost: 20,
        ),
      ];

      getRepairs.controller.add(Right(repairs));
      await Future<void>.delayed(Duration.zero); // Let it load

      final states = <RepairsState>[];
      final subscription = cubit.stream.listen(states.add);

      cubit.search('Ahmed');
      await Future<void>.delayed(Duration.zero);

      expect(states.length, 1);
      expect(states.first, isA<RepairsLoaded>());
      final loaded = states.first as RepairsLoaded;
      expect(loaded.isSearchActive, true);
      expect(loaded.repairs.length, 1);
      expect(loaded.repairs.first.customer.name, 'Ahmed');

      await subscription.cancel();
    });
  });
}
