import 'package:equatable/equatable.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';

abstract class AnalyticsState extends Equatable {
  const AnalyticsState();

  @override
  List<Object> get props => [];
}

class AnalyticsInitial extends AnalyticsState {}

class AnalyticsLoading extends AnalyticsState {}

class AnalyticsLoaded extends AnalyticsState {
  const AnalyticsLoaded({
    required this.revenueReport,
    required this.inventoryReport,
    required this.customerReport,
  });

  final RevenueReport revenueReport;
  final InventoryPerformanceReport inventoryReport;
  final CustomerActivityReport customerReport;

  @override
  List<Object> get props => [revenueReport, inventoryReport, customerReport];
}

class AnalyticsError extends AnalyticsState {
  const AnalyticsError(this.message);
  final String message;

  @override
  List<Object> get props => [message];
}
