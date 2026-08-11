import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/core/usecases/usecase.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';
import 'package:warshaty/features/customers/domain/repositories/customer_repository.dart';

class GetCustomers implements StreamUseCase<List<CustomerEntity>, NoParams> {
  GetCustomers(this._repository);
  final CustomerRepository _repository;

  @override
  Stream<Either<Failure, List<CustomerEntity>>> call(NoParams params) => _repository.watchAll();
}

class GetCustomerDetails implements StreamUseCase<CustomerEntity?, int> {
  GetCustomerDetails(this._repository);
  final CustomerRepository _repository;

  @override
  Stream<Either<Failure, CustomerEntity?>> call(int id) => _repository.watchById(id);
}

class SearchCustomers implements UseCase<List<CustomerEntity>, String> {
  SearchCustomers(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, List<CustomerEntity>>> call(String query) => _repository.search(query);
}

class AddCustomer implements UseCase<int, CustomerParams> {
  AddCustomer(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, int>> call(CustomerParams params) => _repository.add(params);
}

class UpdateCustomerParams {

  UpdateCustomerParams({required this.id, required this.params});
  final int id;
  final CustomerParams params;
}

class UpdateCustomer implements UseCase<bool, UpdateCustomerParams> {
  UpdateCustomer(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, bool>> call(UpdateCustomerParams params) => _repository.update(params.id, params.params);
}

class DeleteCustomer implements UseCase<void, int> {
  DeleteCustomer(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, void>> call(int id) => _repository.delete(id);
}

class GetCustomerDebt implements UseCase<double, int> {
  GetCustomerDebt(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, double>> call(int customerId) => _repository.getDebt(customerId);
}

class GetCustomerRepairs implements UseCase<List<CustomerRepairInfo>, int> {
  GetCustomerRepairs(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, List<CustomerRepairInfo>>> call(int customerId) => _repository.getCustomerRepairs(customerId);
}

class GetCustomerPayments implements UseCase<List<CustomerPaymentInfo>, int> {
  GetCustomerPayments(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, List<CustomerPaymentInfo>>> call(int customerId) => _repository.getCustomerPayments(customerId);
}

class GetCustomerById implements UseCase<CustomerEntity?, int> {
  GetCustomerById(this._repository);
  final CustomerRepository _repository;

  @override
  Future<Either<Failure, CustomerEntity?>> call(int id) => _repository.getById(id);
}
