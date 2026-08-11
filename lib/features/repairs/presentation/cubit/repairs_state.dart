import 'package:equatable/equatable.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';

abstract class RepairsState extends Equatable {
  const RepairsState();

  @override
  List<Object?> get props => [];
}

class RepairsInitial extends RepairsState {}

class RepairsLoading extends RepairsState {}

class RepairsLoaded extends RepairsState {

  const RepairsLoaded(this.repairs, {this.isSearchActive = false});
  final List<RepairEntity> repairs;
  final bool isSearchActive;

  @override
  List<Object?> get props => [repairs, isSearchActive];
}

class RepairsError extends RepairsState {

  const RepairsError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
