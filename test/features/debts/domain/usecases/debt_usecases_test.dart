import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';

class FakeDebtRepository implements DebtRepository {
  bool shouldFail = false;
  int? lastCustomerId;
  double? lastAmount;
  String? lastNotes;

  @override
  Future<Either<Failure, void>> recordGeneralPayment(int customerId, double amount, String? notes) async {
    if (shouldFail) return const Left(DatabaseFailure('Payment failed'));
    lastCustomerId = customerId;
    lastAmount = amount;
    lastNotes = notes;
    return const Right(null);
  }

  @override
  Stream<Either<Failure, List<CustomerDebtSummary>>> watchCustomerDebts() {
    if (shouldFail) return Stream.value(const Left(DatabaseFailure('Watch debts failed')));
    return Stream.value(const Right([]));
  }

  @override
  Stream<Either<Failure, List<PaymentRecord>>> watchPaymentsHistory() {
    if (shouldFail) return Stream.value(const Left(DatabaseFailure('Watch payments failed')));
    return Stream.value(const Right([]));
  }

  @override
  Future<Either<Failure, List<PaymentRecord>>> getPaymentsByCustomer(int customerId) async {
    return const Right([]);
  }
}

void main() {
  group('Debt UseCases', () {
    late FakeDebtRepository repository;

    setUp(() {
      repository = FakeDebtRepository();
    });

    test('RecordGeneralPayment forwards to repository on success', () async {
      final usecase = RecordGeneralPayment(repository);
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

    test('RecordGeneralPayment returns Failure when repository fails', () async {
      repository.shouldFail = true;
      final usecase = RecordGeneralPayment(repository);
      const params = RecordGeneralPaymentParams(
        customerId: 1,
        amount: 50,
      );

      final result = await usecase(params);
      
      expect(result.isLeft(), true);
      result.fold(
        (l) => expect(l, isA<DatabaseFailure>()),
        (r) => fail('Should be left'),
      );
    });
  });
}
