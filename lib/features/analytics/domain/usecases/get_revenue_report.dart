import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';
import 'package:warshaty/features/analytics/domain/entities/reports.dart';
import 'package:warshaty/features/analytics/domain/repositories/analytics_repository.dart';

class GetRevenueReport implements UseCase<RevenueReport, DateRange> {
  GetRevenueReport(this._repository);
  final AnalyticsRepository _repository;

  @override
  Future<Either<Failure, RevenueReport>> call(DateRange params) {
    return _repository.getRevenueReport(params);
  }
}
