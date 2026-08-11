import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/features/customers/presentation/cubit/customer_details_state.dart';
import 'package:warshaty/features/customers/domain/usecases/get_customer_full_profile.dart';

class CustomerDetailsCubit extends Cubit<CustomerDetailsState> {

  CustomerDetailsCubit({
    required this.customerId,
    required this.getCustomerFullProfile,
  }) : super(CustomerDetailsInitial()) {
    loadProfile();
  }
  final int customerId;
  final GetCustomerFullProfile getCustomerFullProfile;

  Future<void> loadProfile() async {
    emit(CustomerDetailsLoading());
    
    final profileEither = await getCustomerFullProfile(customerId);
    
    if (isClosed) return;
    
    profileEither.fold(
      (failure) => emit(CustomerDetailsError(failure.message)),
      (profile) => emit(CustomerDetailsLoaded(profile: profile)),
    );
  }


}
