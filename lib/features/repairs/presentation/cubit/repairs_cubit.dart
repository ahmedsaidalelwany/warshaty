import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';
import 'package:warshaty/features/repairs/presentation/cubit/repairs_state.dart';

class RepairsCubit extends Cubit<RepairsState> {
  RepairsCubit({required this.getRepairs, required this.deleteRepair})
    : super(RepairsInitial()) {
    loadRepairs();
  }

  final GetRepairs getRepairs;
  final DeleteRepair deleteRepair;

  StreamSubscription<Either<Failure, List<RepairEntity>>>? _subscription;
  List<RepairEntity> _allRepairs = [];

  void loadRepairs() {
    emit(RepairsLoading());
    unawaited(_subscription?.cancel());
    _subscription = getRepairs(NoParams()).listen((failureOrRepairs) {
      failureOrRepairs.fold((failure) => emit(RepairsError(failure.message)), (
        repairs,
      ) {
        _allRepairs = repairs;
        emit(RepairsLoaded(repairs));
      });
    });
  }

  void search(String query) {
    if (query.trim().isEmpty) {
      emit(RepairsLoaded(_allRepairs));
      return;
    }

    final q = query.toLowerCase();
    final filtered = _allRepairs
        .where(
          (r) =>
              r.customer.name.toLowerCase().contains(q) ||
              r.customer.phone.contains(q) ||
              r.bikeModel.toLowerCase().contains(q) ||
              (r.bikePlate?.toLowerCase().contains(q) ?? false),
        )
        .toList();

    emit(RepairsLoaded(filtered, isSearchActive: true));
  }

  Future<void> delete(int id) async {
    final result = await deleteRepair(id);
    result.fold(
      (failure) =>
          emit(RepairsError(failure.message)), // Ideally use BlocListener in UI
      (_) {}, // The stream will auto-update the list
    );
  }

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
