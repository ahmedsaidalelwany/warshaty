import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/analytics/data/datasources/analytics_local_data_source.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';
import 'package:warshaty/features/analytics/domain/repositories/analytics_repository.dart';

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  AnalyticsRepositoryImpl(this._localDataSource);
  final AnalyticsLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, RevenueReport>> getRevenueReport(
    DateRange range,
  ) async {
    try {
      final report = await _localDataSource.getRevenueReport(range);
      return Right(report);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, InventoryPerformanceReport>>
  getInventoryPerformanceReport() async {
    try {
      final report = await _localDataSource.getInventoryPerformanceReport();
      return Right(report);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CustomerActivityReport>>
  getCustomerActivityReport() async {
    try {
      final report = await _localDataSource.getCustomerActivityReport();
      return Right(report);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
