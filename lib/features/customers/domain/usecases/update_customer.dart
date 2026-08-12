import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';

class UpdateCustomer implements UseCase<bool, UpdateCustomerParams> {
  UpdateCustomer(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, bool>> call(UpdateCustomerParams params) =>
      _repository.update(params.id, params.params);
}

class UpdateCustomerParams {
  UpdateCustomerParams({required this.id, required this.params});
  final int id;
  final CustomerParams params;
}
