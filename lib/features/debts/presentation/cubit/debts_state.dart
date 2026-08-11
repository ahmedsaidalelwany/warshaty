import 'package:equatable/equatable.dart';
import '../../domain/entities/debt_entity.dart';

abstract class DebtsState extends Equatable {
  const DebtsState();

  @override
  List<Object?> get props => [];
}

class DebtsInitial extends DebtsState {}

class DebtsLoading extends DebtsState {}

class DebtsLoaded extends DebtsState {
  final List<CustomerDebtSummary> customerDebts;
  final List<PaymentRecord> paymentHistory;

  const DebtsLoaded({
    required this.customerDebts,
    required this.paymentHistory,
  });

  @override
  List<Object?> get props => [customerDebts, paymentHistory];
}

class DebtsError extends DebtsState {
  final String message;

  const DebtsError(this.message);

  @override
  List<Object?> get props => [message];
}
