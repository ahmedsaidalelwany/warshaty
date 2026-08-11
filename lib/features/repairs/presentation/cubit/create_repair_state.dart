import 'package:equatable/equatable.dart';

abstract class CreateRepairState extends Equatable {
  const CreateRepairState();

  @override
  List<Object?> get props => [];
}

class CreateRepairInitial extends CreateRepairState {}

class CreateRepairLoading extends CreateRepairState {}

class CreateRepairSuccess extends CreateRepairState {

  const CreateRepairSuccess(this.repairId);
  final int repairId;

  @override
  List<Object?> get props => [repairId];
}

class CreateRepairError extends CreateRepairState {

  const CreateRepairError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
