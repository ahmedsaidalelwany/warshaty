import 'package:equatable/equatable.dart';

abstract class CreateRepairState extends Equatable {
  const CreateRepairState();

  @override
  List<Object?> get props => [];
}

class CreateRepairInitial extends CreateRepairState {}

class CreateRepairLoading extends CreateRepairState {}

class CreateRepairSuccess extends CreateRepairState {
  final int repairId;

  const CreateRepairSuccess(this.repairId);

  @override
  List<Object?> get props => [repairId];
}

class CreateRepairError extends CreateRepairState {
  final String message;

  const CreateRepairError(this.message);

  @override
  List<Object?> get props => [message];
}
