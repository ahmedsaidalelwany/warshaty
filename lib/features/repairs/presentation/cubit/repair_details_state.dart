import 'package:equatable/equatable.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';

abstract class RepairDetailsState extends Equatable {
  const RepairDetailsState();

  @override
  List<Object?> get props => [];
}

class RepairDetailsInitial extends RepairDetailsState {}

class RepairDetailsLoading extends RepairDetailsState {}

class RepairDetailsLoaded extends RepairDetailsState {

  const RepairDetailsLoaded(this.repair);
  final RepairEntity repair;

  @override
  List<Object?> get props => [repair];
}

class RepairDetailsError extends RepairDetailsState {

  const RepairDetailsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class RepairDetailsOperationSuccess extends RepairDetailsState {

  const RepairDetailsOperationSuccess(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
