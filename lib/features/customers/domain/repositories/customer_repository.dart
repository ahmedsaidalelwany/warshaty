import 'package:dartz/dartz.dart';
import 'package:warshaty/core/error/failures.dart';
import 'package:warshaty/features/customers/domain/entities/customer_entity.dart';

abstract class CustomerRepository {
  Stream<Either<Failure, List<CustomerEntity>>> watchAll();
  Stream<Either<Failure, CustomerEntity?>> watchById(int id);
  Future<Either<Failure, List<CustomerEntity>>> search(String query);
  Future<Either<Failure, CustomerEntity?>> getById(int id);
  Future<Either<Failure, int>> add(CustomerParams params);
  Future<Either<Failure, bool>> update(int id, CustomerParams params);
  Future<Either<Failure, void>> delete(int id);
  Future<Either<Failure, double>> getDebt(int customerId);
  Future<Either<Failure, List<CustomerRepairInfo>>> getCustomerRepairs(
    int customerId,
  );
  Future<Either<Failure, List<CustomerPaymentInfo>>> getCustomerPayments(
    int customerId,
  );
}
