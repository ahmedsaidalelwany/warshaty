import '../entities/customer_entity.dart';

/// Abstract repository interface for customer operations.
///
/// Defined in the domain layer. Implemented by the data layer.
/// Presentation layer depends on this interface — never on the implementation.
abstract class CustomerRepository {
  /// Watches all customers, ordered alphabetically.
  Stream<List<CustomerEntity>> watchAll();

  /// Watches a single customer by [id].
  Stream<CustomerEntity?> watchById(int id);

  /// Searches customers by name or phone.
  Future<List<CustomerEntity>> search(String query);

  /// Retrieves a single customer by [id].
  Future<CustomerEntity?> getById(int id);

  /// Creates a new customer. Returns the generated ID.
  Future<int> add(CustomerParams params);

  /// Updates an existing customer identified by [id].
  Future<bool> update(int id, CustomerParams params);

  /// Deletes a customer and cascades cleanup (restores inventory, removes payments).
  Future<void> delete(int id);

  /// Calculates the total remaining debt for a customer.
  Future<double> getDebt(int customerId);
}
