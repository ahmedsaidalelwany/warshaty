import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';

class SearchCustomers implements UseCase<List<CustomerEntity>, String> {
  SearchCustomers(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, List<CustomerEntity>>> call(String query) =>
      _repository.search(query);
}
