import 'package:equatable/equatable.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';

abstract class CustomerDetailsState extends Equatable {
  const CustomerDetailsState();

  @override
  List<Object?> get props => [];
}

class CustomerDetailsInitial extends CustomerDetailsState {}

class CustomerDetailsLoading extends CustomerDetailsState {}

class CustomerDetailsLoaded extends CustomerDetailsState {

  const CustomerDetailsLoaded({
    required this.customer,
    required this.repairs,
    required this.payments,
  });
  final CustomerEntity customer;
  final List<CustomerRepairInfo> repairs;
  final List<CustomerPaymentInfo> payments;

  @override
  List<Object?> get props => [customer, repairs, payments];
}

class CustomerDetailsError extends CustomerDetailsState {

  const CustomerDetailsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
