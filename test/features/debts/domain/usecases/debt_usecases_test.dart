import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

import '../../../../helpers/fake_notification_service.dart';

class FakeDebtRepository implements DebtRepository {
  bool shouldFail = false;
  int? lastCustomerId;
  double? lastAmount;
  String? lastNotes;

  @override
  Future<Either<Failure, void>> recordGeneralPayment(
    int customerId,
    double amount,
    String? notes,
  ) async {
    if (shouldFail) return const Left(DatabaseFailure('Payment failed'));
    lastCustomerId = customerId;
    lastAmount = amount;
    lastNotes = notes;
    return const Right(null);
  }

  @override
  Stream<Either<Failure, List<CustomerDebtSummary>>> watchCustomerDebts() {
    if (shouldFail)
      return Stream.value(const Left(DatabaseFailure('Watch debts failed')));
    return Stream.value(const Right([]));
  }

  @override
  Stream<Either<Failure, List<PaymentRecord>>> watchPaymentsHistory() {
    if (shouldFail)
      return Stream.value(const Left(DatabaseFailure('Watch payments failed')));
    return Stream.value(const Right([]));
  }

  @override
  Future<Either<Failure, List<PaymentRecord>>> getPaymentsByCustomer(
    int customerId,
  ) async {
    return const Right([]);
  }

  @override
  Stream<Either<Failure, List<ScheduledPaymentEntity>>>
  watchScheduledPayments() {
    return Stream.value(const Right([]));
  }

  @override
  Future<Either<Failure, List<ScheduledPaymentEntity>>>
  getScheduledPaymentsByCustomer(int customerId) async {
    return const Right([]);
  }

  @override
  Future<Either<Failure, void>> schedulePayment(
    int customerId,
    int? repairId,
    double amount,
    DateTime dueDate,
    String? notes,
  ) async {
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> confirmScheduledPayment(
    int scheduledPaymentId,
  ) async {
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> deletePayment(int paymentId) async {
    return const Right(null);
  }
}

class FakeRepairRepository implements RepairRepository {
  @override
  Future<Either<Failure, List<RepairEntity>>> getRepairsByCustomer(
    int customerId,
  ) async {
    return const Right([]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('Debt UseCases', () {
    late FakeDebtRepository repository;
    late FakeRepairRepository repairRepository;
    late FakeNotificationService notificationService;

    setUp(() {
      repository = FakeDebtRepository();
      repairRepository = FakeRepairRepository();
      notificationService = FakeNotificationService();
    });

    test('RecordGeneralPayment forwards to repository on success', () async {
      final usecase = RecordGeneralPayment(
        repository,
        repairRepository,
        notificationService,
      );
      const params = RecordGeneralPaymentParams(
        customerId: 1,
        amount: 50,
        notes: 'Test Payment',
      );

      final result = await usecase(params);

      expect(result.isRight(), true);
      expect(repository.lastCustomerId, 1);
      expect(repository.lastAmount, 50.0);
      expect(repository.lastNotes, 'Test Payment');
    });

    test(
      'RecordGeneralPayment returns Failure when repository fails',
      () async {
        repository.shouldFail = true;
        final usecase = RecordGeneralPayment(
          repository,
          repairRepository,
          notificationService,
        );
        const params = RecordGeneralPaymentParams(customerId: 1, amount: 50);

        final result = await usecase(params);

        expect(result.isLeft(), true);
        result.fold(
          (l) => expect(l, isA<DatabaseFailure>()),
          (r) => fail('Should be left'),
        );
      },
    );
  });
}
