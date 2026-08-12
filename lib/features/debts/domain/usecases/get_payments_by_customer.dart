import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';

class GetPaymentsByCustomer implements UseCase<List<PaymentRecord>, int> {
  GetPaymentsByCustomer(this._repository);
  final DebtRepository _repository;

  @override
  Future<Either<Failure, List<PaymentRecord>>> call(int customerId) {
    return _repository.getPaymentsByCustomer(customerId);
  }
}
