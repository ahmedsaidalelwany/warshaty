import 'package:equatable/equatable.dart';
import 'package:warshaty/features/customers/domain/entities/customer_full_profile_entity.dart';

abstract class CustomerDetailsState extends Equatable {
  const CustomerDetailsState();

  @override
  List<Object?> get props => [];
}

class CustomerDetailsInitial extends CustomerDetailsState {}

class CustomerDetailsLoading extends CustomerDetailsState {}

class CustomerDetailsLoaded extends CustomerDetailsState {

  const CustomerDetailsLoaded({
    required this.profile,
  });
  final CustomerFullProfileEntity profile;

  @override
  List<Object?> get props => [profile];
}

class CustomerDetailsError extends CustomerDetailsState {

  const CustomerDetailsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
