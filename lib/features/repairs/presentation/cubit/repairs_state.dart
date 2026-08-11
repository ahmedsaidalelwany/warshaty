import 'package:equatable/equatable.dart';
import '../../domain/entities/repair_entity.dart';

abstract class RepairsState extends Equatable {
  const RepairsState();

  @override
  List<Object?> get props => [];
}

class RepairsInitial extends RepairsState {}

class RepairsLoading extends RepairsState {}

class RepairsLoaded extends RepairsState {
  final List<RepairEntity> repairs;
  final bool isSearchActive;

  const RepairsLoaded(this.repairs, {this.isSearchActive = false});

  @override
  List<Object?> get props => [repairs, isSearchActive];
}

class RepairsError extends RepairsState {
  final String message;

  const RepairsError(this.message);

  @override
  List<Object?> get props => [message];
}
