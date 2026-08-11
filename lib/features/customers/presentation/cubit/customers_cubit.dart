import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/domain/usecases/customer_usecases.dart';
import 'package:warshaty/features/customers/presentation/cubit/customers_state.dart';

class CustomersCubit extends Cubit<CustomersState> {

  CustomersCubit({
    required this.getCustomers,
    required this.getCustomerDetails,
    required this.searchCustomers,
    required this.addCustomer,
    required this.updateCustomer,
    required this.deleteCustomer,
    required this.getCustomerDebt,
  }) : super(CustomersInitial()) {
    loadCustomers();
  }
  final GetCustomers getCustomers;
  final GetCustomerDetails getCustomerDetails;
  final SearchCustomers searchCustomers;
  final AddCustomer addCustomer;
  final UpdateCustomer updateCustomer;
  final DeleteCustomer deleteCustomer;
  final GetCustomerDebt getCustomerDebt;

  StreamSubscription<Either<Failure, List<CustomerEntity>>>? _customersSubscription;

  void loadCustomers() {
    emit(CustomersLoading());
    unawaited(_customersSubscription?.cancel());
    _customersSubscription = getCustomers(NoParams()).listen(
      (failureOrCustomers) {
        failureOrCustomers.fold(
          (failure) => emit(CustomersError(failure.message)),
          (customers) => emit(CustomersLoaded(customers)),
        );
      },
    );
  }

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      loadCustomers();
      return;
    }
    
    emit(CustomersLoading());
    unawaited(_customersSubscription?.cancel());
    
    final result = await searchCustomers(query);
    result.fold(
      (failure) => emit(CustomersError(failure.message)),
      (customers) => emit(CustomersLoaded(customers, isSearchActive: true)),
    );
  }

  Future<void> add(CustomerParams params) async {
    final result = await addCustomer(params);
    result.fold(
      (failure) => emit(CustomersError(failure.message)),
      (_) {
        emit(const CustomerOperationSuccess('Customer added successfully'));
        loadCustomers();
      },
    );
  }

  Future<void> update(int id, CustomerParams params) async {
    final result = await updateCustomer(UpdateCustomerParams(id: id, params: params));
    result.fold(
      (failure) => emit(CustomersError(failure.message)),
      (_) {
        emit(const CustomerOperationSuccess('Customer updated successfully'));
        loadCustomers();
      },
    );
  }

  Future<void> delete(int id) async {
    final result = await deleteCustomer(id);
    result.fold(
      (failure) => emit(CustomersError(failure.message)),
      (_) {
        emit(const CustomerOperationSuccess('Customer deleted successfully'));
        loadCustomers();
      },
    );
  }

  @override
  Future<void> close() {
    unawaited(_customersSubscription?.cancel());
    return super.close();
  }
}
