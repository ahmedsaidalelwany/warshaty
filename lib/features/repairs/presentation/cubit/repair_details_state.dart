import 'package:equatable/equatable.dart';
import '../../domain/entities/repair_entity.dart';

abstract class RepairDetailsState extends Equatable {
  const RepairDetailsState();

  @override
  List<Object?> get props => [];
}

class RepairDetailsInitial extends RepairDetailsState {}

class RepairDetailsLoading extends RepairDetailsState {}

class RepairDetailsLoaded extends RepairDetailsState {
  final RepairEntity repair;

  const RepairDetailsLoaded(this.repair);

  @override
  List<Object?> get props => [repair];
}

class RepairDetailsError extends RepairDetailsState {
  final String message;

  const RepairDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

class RepairDetailsOperationSuccess extends RepairDetailsState {
  final String message;

  const RepairDetailsOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}
