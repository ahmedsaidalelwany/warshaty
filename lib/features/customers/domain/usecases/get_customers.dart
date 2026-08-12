import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';

class GetCustomers implements StreamUseCase<List<CustomerEntity>, NoParams> {
  GetCustomers(this._repository);
  final CustomerRepository _repository;

  @override
  Stream<Either<Failure, List<CustomerEntity>>> call(NoParams params) =>
      _repository.watchAll();
}
