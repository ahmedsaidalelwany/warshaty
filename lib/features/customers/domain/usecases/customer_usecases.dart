import '../entities/customer_entity.dart';
import '../repositories/customer_repository.dart';

/// Watches all customers as a reactive stream.
class GetCustomers {
  final CustomerRepository _repository;
  GetCustomers(this._repository);

  Stream<List<CustomerEntity>> call() => _repository.watchAll();
}

/// Watches a single customer by ID.
class GetCustomerDetails {
  final CustomerRepository _repository;
  GetCustomerDetails(this._repository);

  Stream<CustomerEntity?> call(int id) => _repository.watchById(id);
}

/// Searches customers by name or phone.
class SearchCustomers {
  final CustomerRepository _repository;
  SearchCustomers(this._repository);

  Future<List<CustomerEntity>> call(String query) => _repository.search(query);
}

/// Adds a new customer.
class AddCustomer {
  final CustomerRepository _repository;
  AddCustomer(this._repository);

  Future<int> call(CustomerParams params) => _repository.add(params);
}

/// Updates an existing customer.
class UpdateCustomer {
  final CustomerRepository _repository;
  UpdateCustomer(this._repository);

  Future<bool> call(int id, CustomerParams params) => _repository.update(id, params);
}

/// Deletes a customer and cascades cleanup.
class DeleteCustomer {
  final CustomerRepository _repository;
  DeleteCustomer(this._repository);

  Future<void> call(int id) => _repository.delete(id);
}

/// Gets the total remaining debt for a customer.
class GetCustomerDebt {
  final CustomerRepository _repository;
  GetCustomerDebt(this._repository);

  Future<double> call(int customerId) => _repository.getDebt(customerId);
}
