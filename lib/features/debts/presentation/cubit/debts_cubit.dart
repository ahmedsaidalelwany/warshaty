import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/presentation/cubit/debts_state.dart';

class DebtsCubit extends Cubit<DebtsState> {
  DebtsCubit({
    required this._getCustomerDebts,
    required this._getPaymentsHistory,
    required this._recordGeneralPayment,
    required this._getScheduledPayments,
    required this._deletePayment,
    required this._schedulePayment,
    required this._confirmScheduledPayment,
  }) : super(DebtsInitial());
  final GetCustomerDebts _getCustomerDebts;
  final GetPaymentsHistory _getPaymentsHistory;
  final RecordGeneralPayment _recordGeneralPayment;
  final GetScheduledPayments _getScheduledPayments;
  final DeletePayment _deletePayment;
  final SchedulePayment _schedulePayment;
  final ConfirmScheduledPayment _confirmScheduledPayment;

  StreamSubscription<dynamic>? _debtsSubscription;

  void loadData() {
    emit(DebtsLoading());

    _debtsSubscription?.cancel();

    final debtsStream = _getCustomerDebts(NoParams());
    final paymentsStream = _getPaymentsHistory(NoParams());
    final scheduledStream = _getScheduledPayments(NoParams());

    _debtsSubscription = Rx.combineLatest3(
      debtsStream,
      paymentsStream,
      scheduledStream,
      (
        Either<Failure, List<CustomerDebtSummary>> debtsEither,
        Either<Failure, List<PaymentRecord>> paymentsEither,
        Either<Failure, List<ScheduledPaymentEntity>> scheduledEither,
      ) {
        if (debtsEither.isLeft())
          return DebtsError(debtsEither.fold((l) => l.message, (_) => ''));
        if (paymentsEither.isLeft())
          return DebtsError(paymentsEither.fold((l) => l.message, (_) => ''));
        if (scheduledEither.isLeft())
          return DebtsError(scheduledEither.fold((l) => l.message, (_) => ''));

        return DebtsLoaded(
          customerDebts: debtsEither.getOrElse(() => []),
          paymentHistory: paymentsEither.getOrElse(() => []),
          scheduledPayments: scheduledEither.getOrElse(() => []),
        );
      },
    ).listen(emit);
  }

  Future<void> recordPayment(
    int customerId,
    double amount,
    String? notes,
  ) async {
    final result = await _recordGeneralPayment(
      RecordGeneralPaymentParams(
        customerId: customerId,
        amount: amount,
        notes: notes,
      ),
    );

    result.fold((failure) => emit(DebtsError(failure.message)), (_) {});
  }

  Future<void> deletePayment(int paymentId) async {
    final result = await _deletePayment(paymentId);
    result.fold((failure) => emit(DebtsError(failure.message)), (_) {});
  }

  Future<void> schedulePayment(
    int customerId,
    int? repairId,
    double amount,
    DateTime dueDate,
    String? notes,
  ) async {
    final result = await _schedulePayment(
      SchedulePaymentParams(
        customerId: customerId,
        repairId: repairId,
        amount: amount,
        dueDate: dueDate,
        notes: notes,
      ),
    );
    result.fold((failure) => emit(DebtsError(failure.message)), (_) {});
  }

  Future<void> confirmScheduledPayment(int scheduledPaymentId) async {
    final result = await _confirmScheduledPayment(scheduledPaymentId);
    result.fold((failure) => emit(DebtsError(failure.message)), (_) {});
  }

  @override
  Future<void> close() {
    _debtsSubscription?.cancel();
    return super.close();
  }
}
