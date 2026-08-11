import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/core/services/notification_service.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';
import 'package:warshaty/features/repairs/domain/repositories/repair_repository.dart';

class GetCustomerDebts implements StreamUseCase<List<CustomerDebtSummary>, NoParams> {
  GetCustomerDebts(this._repository);
  final DebtRepository _repository;
  
  @override
  Stream<Either<Failure, List<CustomerDebtSummary>>> call(NoParams params) {
    return _repository.watchCustomerDebts();
  }
}

class GetPaymentsHistory implements StreamUseCase<List<PaymentRecord>, NoParams> {
  GetPaymentsHistory(this._repository);
  final DebtRepository _repository;
  
  @override
  Stream<Either<Failure, List<PaymentRecord>>> call(NoParams params) {
    return _repository.watchPaymentsHistory();
  }
}

class RecordGeneralPaymentParams {

  const RecordGeneralPaymentParams({
    required this.customerId,
    required this.amount,
    this.notes,
  });
  final int customerId;
  final double amount;
  final String? notes;
}

class RecordGeneralPayment implements UseCase<void, RecordGeneralPaymentParams> {
  RecordGeneralPayment(this._repository, this._repairRepository, this._notificationService);
  final DebtRepository _repository;
  final RepairRepository _repairRepository;
  final NotificationService _notificationService;
  
  @override
  Future<Either<Failure, void>> call(RecordGeneralPaymentParams params) async {
    // We need to identify affected repairs to cancel their reminders.
    // Let's fetch before, but we can't easily map the payment to exact repairs since the repo does it.
    // Instead, just fetch all customer's repairs after payment, and any that are <= 0, cancel them.
    final result = await _repository.recordGeneralPayment(params.customerId, params.amount, params.notes);
    return result.fold(
      (failure) => Left(failure),
      (success) async {
        final repairsResult = await _repairRepository.getRepairsByCustomer(params.customerId);
        await repairsResult.fold(
          (f) async {},
          (repairs) async {
            for (final repair in repairs) {
              if (repair.remainingAmount <= 0) {
                try {
                  await _notificationService.cancelDebtReminder(repair.id);
                } catch (_) {}
              }
            }
          },
        );
        return Right(success);
      }
    );
  }
}

class GetPaymentsByCustomer implements UseCase<List<PaymentRecord>, int> {
  GetPaymentsByCustomer(this._repository);
  final DebtRepository _repository;
  
  @override
  Future<Either<Failure, List<PaymentRecord>>> call(int customerId) {
    return _repository.getPaymentsByCustomer(customerId);
  }
}
