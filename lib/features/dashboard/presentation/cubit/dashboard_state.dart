import 'package:equatable/equatable.dart';
import 'package:warshaty/features/dashboard/domain/entities/dashboard_entity.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {

  const DashboardLoaded(this.summary);
  final DashboardSummaryEntity summary;

  @override
  List<Object?> get props => [summary];
}

class DashboardError extends DashboardState {

  const DashboardError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
