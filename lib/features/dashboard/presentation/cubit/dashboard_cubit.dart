import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/dashboard/domain/usecases/dashboard_usecases.dart';
import 'package:warshaty/features/dashboard/presentation/cubit/dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {

  DashboardCubit(this._getDashboardSummary) : super(DashboardInitial());
  final GetDashboardSummary _getDashboardSummary;
  StreamSubscription<dynamic>? _subscription;

  void loadDashboard() {
    emit(DashboardLoading());
    _subscription?.cancel();
    _subscription = _getDashboardSummary(NoParams()).listen(
      (failureOrSummary) {
        failureOrSummary.fold(
          (failure) => emit(DashboardError(failure.message)),
          (summary) => emit(DashboardLoaded(summary)),
        );
      },
      onError: (Object error) {
        emit(DashboardError(error.toString()));
      },
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
