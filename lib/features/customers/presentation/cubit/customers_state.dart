import 'package:equatable/equatable.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';

abstract class CustomersState extends Equatable {
  const CustomersState();

  @override
  List<Object?> get props => [];
}

class CustomersInitial extends CustomersState {}

class CustomersLoading extends CustomersState {}

class CustomersLoaded extends CustomersState {

  const CustomersLoaded(this.customers, {this.isSearchActive = false});
  final List<CustomerEntity> customers;
  final bool isSearchActive;

  @override
  List<Object?> get props => [customers, isSearchActive];
}

class CustomersError extends CustomersState {

  const CustomersError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class CustomerOperationSuccess extends CustomersState {

  const CustomerOperationSuccess(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
