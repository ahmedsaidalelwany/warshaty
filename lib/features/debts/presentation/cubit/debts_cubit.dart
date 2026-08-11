import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';
import 'package:warshaty/features/debts/presentation/cubit/debts_state.dart';

class DebtsCubit extends Cubit<DebtsState> {

  DebtsCubit({
    required GetCustomerDebts getCustomerDebts,
    required GetPaymentsHistory getPaymentsHistory,
    required RecordGeneralPayment recordGeneralPayment,
  })  : _getCustomerDebts = getCustomerDebts,
        _getPaymentsHistory = getPaymentsHistory,
        _recordGeneralPayment = recordGeneralPayment,
        super(DebtsInitial());
  final GetCustomerDebts _getCustomerDebts;
  final GetPaymentsHistory _getPaymentsHistory;
  final RecordGeneralPayment _recordGeneralPayment;

  StreamSubscription<dynamic>? _debtsSubscription;
  StreamSubscription<dynamic>? _paymentsSubscription;

  void loadData() {
    emit(DebtsLoading());

    _debtsSubscription?.cancel();
    _paymentsSubscription?.cancel();

    final debtsStream = _getCustomerDebts(NoParams());
    final paymentsStream = _getPaymentsHistory(NoParams());

    _debtsSubscription = Rx.combineLatest2(
      debtsStream,
      paymentsStream,
      (Either<Failure, List<CustomerDebtSummary>> debtsEither, Either<Failure, List<PaymentRecord>> paymentsEither) {
        return debtsEither.fold(
          (failure) => DebtsError(failure.message),
          (debts) => paymentsEither.fold(
            (failure) => DebtsError(failure.message),
            (payments) => DebtsLoaded(
              customerDebts: debts,
              paymentHistory: payments,
            ),
          ),
        );
      },
    ).listen(emit);
  }

  Future<void> recordPayment(int customerId, double amount, String? notes) async {
    final result = await _recordGeneralPayment(RecordGeneralPaymentParams(
      customerId: customerId,
      amount: amount,
      notes: notes,
    ));

    result.fold(
      (failure) {
        // Here we could emit an error state or a specific error message,
        // but since we are watching the streams, the UI will update automatically on success.
        // For simplicity in this Cubit, we just emit a generic error if it fails.
        // A better approach would be returning the result to the UI.
        emit(DebtsError(failure.message));
      },
      (_) {
        // Success. The stream will automatically emit the new data.
      },
    );
  }

  @override
  Future<void> close() {
    _debtsSubscription?.cancel();
    _paymentsSubscription?.cancel();
    return super.close();
  }
}
