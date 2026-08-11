import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/dashboard_usecases.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final GetDashboardSummary _getDashboardSummary;
  StreamSubscription? _subscription;

  DashboardCubit(this._getDashboardSummary) : super(DashboardInitial());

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
      onError: (error) {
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
