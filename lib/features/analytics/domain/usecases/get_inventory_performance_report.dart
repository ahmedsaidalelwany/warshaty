import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';
import 'package:warshaty/features/analytics/domain/repositories/analytics_repository.dart';

class GetInventoryPerformanceReport
    implements UseCase<InventoryPerformanceReport, NoParams> {
  GetInventoryPerformanceReport(this._repository);
  final AnalyticsRepository _repository;

  @override
  Future<Either<Failure, InventoryPerformanceReport>> call(NoParams params) {
    return _repository.getInventoryPerformanceReport();
  }
}
