import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';

class DeleteCustomer implements UseCase<void, int> {
  DeleteCustomer(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, void>> call(int id) => _repository.delete(id);
}
