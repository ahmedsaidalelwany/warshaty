import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/repairs/domain/usecases/repair_usecases.dart';
import 'package:warshaty/features/repairs/presentation/cubit/repair_details_state.dart';

class RepairDetailsCubit extends Cubit<RepairDetailsState> {
  RepairDetailsCubit({
    required this.getRepairDetails,
    required this.deleteRepair,
    required this.updateRepair,
    required this.removeRepairPart,
    required this.addRepairPayment,
  }) : super(RepairDetailsInitial());

  final GetRepairDetails getRepairDetails;
  final DeleteRepair deleteRepair;
  final UpdateRepair updateRepair;
  final RemoveRepairPart removeRepairPart;
  final AddRepairPayment addRepairPayment;

  StreamSubscription<Either<Failure, RepairEntity?>>? _subscription;
  RepairEntity? _currentRepair;

  void loadDetails(int id) {
    emit(RepairDetailsLoading());
    unawaited(_subscription?.cancel());
    _subscription = getRepairDetails(id).listen(
      (failureOrRepair) {
        failureOrRepair.fold(
          (failure) => emit(RepairDetailsError(failure.message)),
          (repair) {
            if (repair != null) {
              _currentRepair = repair;
              emit(RepairDetailsLoaded(repair));
            } else {
              emit(const RepairDetailsError('Repair not found.'));
            }
          },
        );
      },
    );
  }

  Future<void> updateStatus(RepairStatus status) async {
    if (_currentRepair == null) return;
    final r = _currentRepair!;
    final params = RepairParams(
      customerId: r.customer.id,
      bikeModel: r.bikeModel,
      bikePlate: r.bikePlate,
      problemDescription: r.problemDescription,
      laborCost: r.laborCost,
      status: status,
      createdAt: r.createdAt,
      notes: r.notes,
    );
    final result = await updateRepair(UpdateRepairParams(r.id, params));
    result.fold(
      (failure) => emit(RepairDetailsError(failure.message)),
      (_) {
        emit(const RepairDetailsOperationSuccess('Status updated successfully'));
        loadDetails(r.id);
      },
    );
  }

  Future<void> delete() async {
    if (_currentRepair == null) return;
    final id = _currentRepair!.id;
    final result = await deleteRepair(id);
    result.fold(
      (failure) => emit(RepairDetailsError(failure.message)),
      (_) => emit(const RepairDetailsOperationSuccess('Repair deleted successfully')),
    );
  }

  Future<void> removePart(int repairPartId) async {
    if (_currentRepair == null) return;
    final id = _currentRepair!.id;
    final result = await removeRepairPart(repairPartId);
    result.fold(
      (failure) => emit(RepairDetailsError(failure.message)),
      (_) {
        emit(const RepairDetailsOperationSuccess('Part removed successfully'));
        loadDetails(id);
      },
    );
  }

  Future<void> addPayment(double amount, String? notes) async {
    if (_currentRepair == null) return;
    final r = _currentRepair!;
    final result = await addRepairPayment(AddRepairPaymentParams(r.id, r.customer.id, amount, notes));
    result.fold(
      (failure) => emit(RepairDetailsError(failure.message)),
      (_) {
        emit(const RepairDetailsOperationSuccess('Payment recorded successfully'));
        loadDetails(r.id);
      },
    );
  }

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    return super.close();
  }
}
