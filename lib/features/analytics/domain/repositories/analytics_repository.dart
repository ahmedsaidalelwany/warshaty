import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';

abstract class AnalyticsRepository {
  Future<Either<Failure, RevenueReport>> getRevenueReport(DateRange range);
  Future<Either<Failure, InventoryPerformanceReport>>
  getInventoryPerformanceReport();
  Future<Either<Failure, CustomerActivityReport>> getCustomerActivityReport();
}
