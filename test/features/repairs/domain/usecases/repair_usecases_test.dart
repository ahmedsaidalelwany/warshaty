import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';
import '../../../../helpers/fake_notification_service.dart';
import '../../../../helpers/fake_storage_service.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart' as warshaty;

class FakeRepairRepository implements RepairRepository {
  bool shouldFail = false;
  RepairParams? lastCreatedRepair;
  List<AddRepairPartParams>? lastAddedParts;
  double? lastInitialPayment;

  @override
  Future<Either<Failure, int>> add(RepairParams params) async {
    if (shouldFail) return const Left(DatabaseFailure('Add failed'));
    return const Right(1);
  }

  @override
  Future<Either<Failure, void>> addPart(int repairId, int partId, int quantity, double unitPrice) async {
    if (shouldFail) return const Left(DatabaseFailure('Add part failed'));
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> addPayment(int repairId, int customerId, double amount, String? notes) async {
    if (shouldFail) return const Left(DatabaseFailure('Add payment failed'));
    return const Right(null);
  }

  @override
  Future<Either<Failure, int>> createRepairWithDetails(RepairParams repair, List<AddRepairPartParams> parts, double initialPayment) async {
    if (shouldFail) return const Left(DatabaseFailure('Create with details failed'));
    lastCreatedRepair = repair;
    lastAddedParts = parts;
    lastInitialPayment = initialPayment;
    return const Right(100);
  }

  @override
  Future<Either<Failure, void>> delete(int id) async {
    if (shouldFail) return const Left(DatabaseFailure('Delete failed'));
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> removePart(int repairPartId) async {
    if (shouldFail) return const Left(DatabaseFailure('Remove part failed'));
    return const Right(null);
  }

  @override
  Future<Either<Failure, bool>> update(int id, RepairParams params) async {
    if (shouldFail) return const Left(DatabaseFailure('Update failed'));
    return const Right(true);
  }

  @override
  Stream<Either<Failure, List<RepairEntity>>> watchAll() {
    if (shouldFail) return Stream.value(const Left(DatabaseFailure('Watch all failed')));
    return Stream.value(const Right([]));
  }

  @override
  Stream<Either<Failure, RepairEntity?>> watchById(int id) {
    if (shouldFail) return Stream.value(const Left(DatabaseFailure('Watch by id failed')));
    return Stream.value(const Right(null));
  }

  RepairEntity? mockGetById;

  @override
  Future<Either<Failure, RepairEntity?>> getById(int id) async {
    if (shouldFail) return const Left(DatabaseFailure('Get by id failed'));
    return Right(mockGetById);
  }

  @override
  Future<Either<Failure, List<RepairEntity>>> getRepairsByCustomer(int customerId) async {
    return const Right([]);
  }
}

void main() {
  group('Repair UseCases', () {
    late FakeRepairRepository repository;
    late FakeNotificationService notificationService;
    late FakeStorageService storageService;

    setUp(() {
      repository = FakeRepairRepository();
      notificationService = FakeNotificationService();
      storageService = FakeStorageService();
    });

    const defaultRepair = RepairParams(
      customerId: 1,
      bikeModel: 'Yamaha',
      problemDescription: 'Fix',
      laborCost: 50,
      status: RepairStatus.pending,
    );

    test('CreateRepairWithDetails calls repository correctly on success', () async {
      final usecase = CreateRepairWithDetails(repository, notificationService, storageService);
      const params = CreateRepairWithDetailsParams(
        repair: defaultRepair,
        parts: [
          AddRepairPartParams(repairId: 0, partId: 1, quantity: 2, unitPrice: 10),
        ],
        initialPayment: 50,
      );

      final result = await usecase(params);

      expect(result.isRight(), true);
      result.fold((l) => fail('Should be right'), (r) => expect(r, 100));

      expect(repository.lastCreatedRepair, defaultRepair);
      expect(repository.lastAddedParts?.length, 1);
      expect(repository.lastInitialPayment, 50.0);
    });

    test('CreateRepairWithDetails returns Failure when repository fails', () async {
      repository.shouldFail = true;
      final usecase = CreateRepairWithDetails(repository, notificationService, storageService);
      const params = CreateRepairWithDetailsParams(
        repair: defaultRepair,
        parts: [],
        initialPayment: 0,
      );

      final result = await usecase(params);

      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<DatabaseFailure>()),
        (r) => fail('Should be left'),
      );
    });

    test('CreateRepairWithDetails handles zero parts and zero payment', () async {
      final usecase = CreateRepairWithDetails(repository, notificationService, storageService);
      const params = CreateRepairWithDetailsParams(
        repair: defaultRepair,
        parts: [],
        initialPayment: 0,
      );

      final result = await usecase(params);
      expect(result.isRight(), true);
      expect(repository.lastAddedParts?.isEmpty, true);
      expect(repository.lastInitialPayment, 0.0);
    });

    test('CreateRepairWithDetails succeeds when notification side-effect fails (Safety)', () async {
      notificationService.shouldThrow = true;
      storageService.debtDueNotificationsEnabled = true;
      
      repository.mockGetById = RepairEntity(
        id: 100,
        customer: const RepairCustomerInfo(id: 1, name: 'John', phone: '123'),
        bikeModel: 'Yamaha',
        bikePlate: '123',
        problemDescription: 'Fix',
        laborCost: 50,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        dueDate: DateTime.now().add(const Duration(days: 1)),
        status: RepairStatus.pending,
        parts: [],
        payments: [],
      );
      
      final usecase = CreateRepairWithDetails(repository, notificationService, storageService);
      const params = CreateRepairWithDetailsParams(
        repair: defaultRepair,
        parts: [],
        initialPayment: 0,
      );

      // This should NOT throw an unhandled exception, despite notificationService.shouldThrow = true
      final result = await usecase(params);
      
      // The business transaction must succeed
      expect(result.isRight(), true);
    });
  });
}
