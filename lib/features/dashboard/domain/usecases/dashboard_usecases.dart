import '../entities/dashboard_entity.dart';
import '../repositories/dashboard_repository.dart';

class GetDashboardSummary {
  final DashboardRepository _repository;
  GetDashboardSummary(this._repository);
  Stream<DashboardSummaryEntity> call() => _repository.watchDashboardSummary();
}
