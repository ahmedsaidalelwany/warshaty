import 'package:equatable/equatable.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';

import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';

abstract class DebtsState extends Equatable {
  const DebtsState();

  @override
  List<Object?> get props => [];
}

class DebtsInitial extends DebtsState {}

class DebtsLoading extends DebtsState {}

class DebtsLoaded extends DebtsState {
  const DebtsLoaded({
    required this.customerDebts,
    required this.paymentHistory,
    required this.scheduledPayments,
  });
  final List<CustomerDebtSummary> customerDebts;
  final List<PaymentRecord> paymentHistory;
  final List<ScheduledPaymentEntity> scheduledPayments;

  @override
  List<Object?> get props => [customerDebts, paymentHistory, scheduledPayments];
}

class DebtsError extends DebtsState {
  const DebtsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
