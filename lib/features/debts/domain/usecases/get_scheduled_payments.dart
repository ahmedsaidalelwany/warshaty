import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';

class GetScheduledPayments
    implements StreamUseCase<List<ScheduledPaymentEntity>, NoParams> {
  GetScheduledPayments(this.repository);

  final DebtRepository repository;

  @override
  Stream<Either<Failure, List<ScheduledPaymentEntity>>> call(NoParams params) {
    return repository.watchScheduledPayments();
  }
}
