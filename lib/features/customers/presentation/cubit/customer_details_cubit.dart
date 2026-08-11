import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/domain/usecases/customer_usecases.dart';
import 'package:warshaty/features/customers/presentation/cubit/customer_details_state.dart';

class CustomerDetailsCubit extends Cubit<CustomerDetailsState> {

  CustomerDetailsCubit({
    required this.customerId,
    required this.getCustomerDetails,
    required this.getCustomerRepairs,
    required this.getCustomerPayments,
  }) : super(CustomerDetailsInitial()) {
    _init();
  }
  final int customerId;
  final GetCustomerDetails getCustomerDetails;
  final GetCustomerRepairs getCustomerRepairs;
  final GetCustomerPayments getCustomerPayments;

  StreamSubscription<Either<Failure, CustomerEntity?>>? _customerSubscription;

  void _init() {
    emit(CustomerDetailsLoading());
    
    unawaited(_customerSubscription?.cancel());
    _customerSubscription = getCustomerDetails(customerId).listen(
      (failureOrCustomer) async {
        await failureOrCustomer.fold(
          (failure) async => emit(CustomerDetailsError(failure.message)),
          (customer) async {
            if (customer == null) {
              emit(const CustomerDetailsError('Customer not found'));
              return;
            }

            final repairsResult = await getCustomerRepairs(customerId);
            final paymentsResult = await getCustomerPayments(customerId);

            if (isClosed) return;

            repairsResult.fold(
              (failure) => emit(CustomerDetailsError(failure.message)),
              (repairs) {
                paymentsResult.fold(
                  (failure) => emit(CustomerDetailsError(failure.message)),
                  (payments) {
                    emit(CustomerDetailsLoaded(
                      customer: customer,
                      repairs: repairs,
                      payments: payments,
                    ));
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Future<void> close() {
    unawaited(_customerSubscription?.cancel());
    return super.close();
  }
}
