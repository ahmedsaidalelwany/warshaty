import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/analytics/domain/entities/date_range.dart';
import 'package:warshaty/features/analytics/domain/usecases/analytics_usecases.dart';
import 'package:warshaty/features/analytics/presentation/cubit/analytics_state.dart';

class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit(
    this._getRevenueReport,
    this._getInventoryPerformanceReport,
    this._getCustomerActivityReport,
  ) : super(AnalyticsInitial());

  final GetRevenueReport _getRevenueReport;
  final GetInventoryPerformanceReport _getInventoryPerformanceReport;
  final GetCustomerActivityReport _getCustomerActivityReport;

  Future<void> loadAnalytics({DateRange? revenueRange}) async {
    emit(AnalyticsLoading());

    // Default to last 12 months for revenue if not provided
    final range = revenueRange ?? _getDefaultDateRange();

    final revenueResult = await _getRevenueReport(range);
    final inventoryResult = await _getInventoryPerformanceReport(NoParams());
    final customerResult = await _getCustomerActivityReport(NoParams());

    revenueResult.fold(
      (failure) => emit(AnalyticsError(failure.message)),
      (revenueReport) {
        inventoryResult.fold(
          (failure) => emit(AnalyticsError(failure.message)),
          (inventoryReport) {
            customerResult.fold(
              (failure) => emit(AnalyticsError(failure.message)),
              (customerReport) {
                emit(AnalyticsLoaded(
                  revenueReport: revenueReport,
                  inventoryReport: inventoryReport,
                  customerReport: customerReport,
                ));
              },
            );
          },
        );
      },
    );
  }

  DateRange _getDefaultDateRange() {
    final now = DateTime.now();
    // Go back 11 months so we have exactly 12 months including this month
    final start = DateTime(now.year, now.month - 11, 1);
    final end = DateTime(now.year, now.month + 1, 0); // Last day of current month
    return DateRange.inclusiveBounds(start, end);
  }
}
