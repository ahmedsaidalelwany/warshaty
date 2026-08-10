import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/backup_service.dart';
import '../../data/customer_repository_impl.dart';
import '../../domain/entities/customer_entity.dart';
import '../../domain/repositories/customer_repository.dart';
import '../../domain/usecases/customer_usecases.dart';

// ─── Repository ────────────────────────────────────────────────

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepositoryImpl(ref.watch(databaseProvider));
});

// ─── Use Cases ─────────────────────────────────────────────────

final getCustomersProvider = Provider<GetCustomers>((ref) {
  return GetCustomers(ref.watch(customerRepositoryProvider));
});

final addCustomerProvider = Provider<AddCustomer>((ref) {
  return AddCustomer(ref.watch(customerRepositoryProvider));
});

final updateCustomerProvider = Provider<UpdateCustomer>((ref) {
  return UpdateCustomer(ref.watch(customerRepositoryProvider));
});

final deleteCustomerProvider = Provider<DeleteCustomer>((ref) {
  return DeleteCustomer(ref.watch(customerRepositoryProvider));
});

final getCustomerDetailsProvider = Provider<GetCustomerDetails>((ref) {
  return GetCustomerDetails(ref.watch(customerRepositoryProvider));
});

final getCustomerDebtProvider = Provider<GetCustomerDebt>((ref) {
  return GetCustomerDebt(ref.watch(customerRepositoryProvider));
});

final searchCustomersProvider = Provider<SearchCustomers>((ref) {
  return SearchCustomers(ref.watch(customerRepositoryProvider));
});

// ─── Stream Providers (reactive UI) ────────────────────────────

final customersStreamProvider = StreamProvider<List<CustomerEntity>>((ref) {
  return ref.watch(getCustomersProvider).call();
});

final customerDetailsStreamProvider = StreamProvider.family<CustomerEntity?, int>((ref, id) {
  return ref.watch(getCustomerDetailsProvider).call(id);
});
