import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';

class GetCustomerDebt implements UseCase<double, int> {
  GetCustomerDebt(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, double>> call(int customerId) =>
      _repository.getDebt(customerId);
}
