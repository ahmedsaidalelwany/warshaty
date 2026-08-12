import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';

class GetScheduledPaymentsByCustomer
    implements UseCase<List<ScheduledPaymentEntity>, int> {
  GetScheduledPaymentsByCustomer(this.repository);

  final DebtRepository repository;

  @override
  Future<Either<Failure, List<ScheduledPaymentEntity>>> call(int customerId) {
    return repository.getScheduledPaymentsByCustomer(customerId);
  }
}
