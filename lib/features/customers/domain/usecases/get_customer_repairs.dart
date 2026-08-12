import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';

class GetCustomerRepairs implements UseCase<List<CustomerRepairInfo>, int> {
  GetCustomerRepairs(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, List<CustomerRepairInfo>>> call(int customerId) =>
      _repository.getCustomerRepairs(customerId);
}
