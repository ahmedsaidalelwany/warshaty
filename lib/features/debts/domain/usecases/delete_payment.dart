import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';

class DeletePayment implements UseCase<void, int> {
  DeletePayment(this.repository);

  final DebtRepository repository;

  @override
  Future<Either<Failure, void>> call(int paymentId) {
    return repository.deletePayment(paymentId);
  }
}
