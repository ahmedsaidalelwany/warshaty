import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';
import 'package:warshaty/features/debts/presentation/cubit/debts_cubit.dart';
import 'package:warshaty/features/debts/presentation/cubit/debts_state.dart';

class FakeGetCustomerDebts implements GetCustomerDebts {
  final StreamController<Either<Failure, List<CustomerDebtSummary>>>
  controller = StreamController.broadcast();
  @override
  Stream<Either<Failure, List<CustomerDebtSummary>>> call(NoParams params) =>
      controller.stream;
}

class FakeGetPaymentsHistory implements GetPaymentsHistory {
  final StreamController<Either<Failure, List<PaymentRecord>>> controller =
      StreamController.broadcast();
  @override
  Stream<Either<Failure, List<PaymentRecord>>> call(NoParams params) =>
      controller.stream;
}

class FakeRecordGeneralPayment implements RecordGeneralPayment {
  bool shouldFail = false;
  @override
  Future<Either<Failure, void>> call(RecordGeneralPaymentParams params) async {
    if (shouldFail) return const Left(DatabaseFailure('Payment Failed'));
    return const Right(null);
  }
}

class FakeGetScheduledPayments implements GetScheduledPayments {
  final StreamController<Either<Failure, List<ScheduledPaymentEntity>>>
  controller = StreamController.broadcast();
  @override
  Stream<Either<Failure, List<ScheduledPaymentEntity>>> call(NoParams params) =>
      controller.stream;
  @override
  get repository => throw UnimplementedError();
}

class FakeDeletePayment implements DeletePayment {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Future<Either<Failure, void>> call(int params) async => const Right(null);
  @override
  get repository => throw UnimplementedError();
}

class FakeSchedulePayment implements SchedulePayment {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Future<Either<Failure, void>> call(SchedulePaymentParams params) async =>
      const Right(null);
  @override
  get repository => throw UnimplementedError();
}

class FakeConfirmScheduledPayment implements ConfirmScheduledPayment {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Future<Either<Failure, void>> call(int params) async => const Right(null);
  @override
  get repository => throw UnimplementedError();
}

void main() {
  group('DebtsCubit', () {
    late FakeGetCustomerDebts getCustomerDebts;
    late FakeGetPaymentsHistory getPaymentsHistory;
    late FakeRecordGeneralPayment recordGeneralPayment;
    late FakeGetScheduledPayments getScheduledPayments;
    late FakeDeletePayment deletePayment;
    late FakeSchedulePayment schedulePayment;
    late FakeConfirmScheduledPayment confirmScheduledPayment;
    late DebtsCubit cubit;

    setUp(() {
      getCustomerDebts = FakeGetCustomerDebts();
      getPaymentsHistory = FakeGetPaymentsHistory();
      recordGeneralPayment = FakeRecordGeneralPayment();

      // Ensure we start streams with empty data immediately to trigger Rx.combineLatest2 initially if needed.
      // But we will manually trigger them in tests.

      getScheduledPayments = FakeGetScheduledPayments();
      deletePayment = FakeDeletePayment();
      schedulePayment = FakeSchedulePayment();
      confirmScheduledPayment = FakeConfirmScheduledPayment();

      cubit = DebtsCubit(
        getCustomerDebts: getCustomerDebts,
        getPaymentsHistory: getPaymentsHistory,
        recordGeneralPayment: recordGeneralPayment,
        getScheduledPayments: getScheduledPayments,
        deletePayment: deletePayment,
        schedulePayment: schedulePayment,
        confirmScheduledPayment: confirmScheduledPayment,
      );
    });

    tearDown(() {
      cubit.close();
      getCustomerDebts.controller.close();
      getPaymentsHistory.controller.close();
      getScheduledPayments.controller.close();
    });

    test('initial state is DebtsInitial', () {
      expect(cubit.state, isA<DebtsInitial>());
    });

    test(
      'loadData emits Loading then Loaded when streams yield data',
      () async {
        final states = <DebtsState>[];
        final subscription = cubit.stream.listen(states.add);

        cubit.loadData();

        final debts = [
          const CustomerDebtSummary(
            customer: DebtCustomerInfo(id: 1, name: 'A', phone: '1'),
            totalDebt: 10,
            totalPaid: 0,
          ),
        ];
        final payments = [
          PaymentRecord(
            customer: const DebtCustomerInfo(id: 1, name: 'A', phone: '1'),
            payment: DebtPaymentInfo(
              id: 1,
              customerId: 1,
              amount: 10,
              paymentDate: DateTime.now(),
            ),
          ),
        ];

        getCustomerDebts.controller.add(Right(debts));
        getPaymentsHistory.controller.add(Right(payments));
        getScheduledPayments.controller.add(const Right([]));

        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(states.any((s) => s is DebtsLoading), true);
        expect(states.last, isA<DebtsLoaded>());

        final loaded = states.last as DebtsLoaded;
        expect(loaded.customerDebts, debts);
        expect(loaded.paymentHistory, payments);
        expect(loaded.scheduledPayments, <ScheduledPaymentEntity>[]);

        await subscription.cancel();
      },
    );

    test('loadData emits Error when either stream fails', () async {
      final states = <DebtsState>[];
      final subscription = cubit.stream.listen(states.add);

      cubit.loadData();

      getCustomerDebts.controller.add(const Left(DatabaseFailure('Error 1')));
      getPaymentsHistory.controller.add(const Right([]));
      getScheduledPayments.controller.add(const Right([]));

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(states.last, isA<DebtsError>());
      expect((states.last as DebtsError).message, 'Error 1');

      await subscription.cancel();
    });

    test('recordPayment emits Error on failure', () async {
      final states = <DebtsState>[];
      final subscription = cubit.stream.listen(states.add);

      recordGeneralPayment.shouldFail = true;
      await cubit.recordPayment(1, 50, 'notes');

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(states.last, isA<DebtsError>());
      expect((states.last as DebtsError).message, 'Payment Failed');

      await subscription.cancel();
    });
  });
}
