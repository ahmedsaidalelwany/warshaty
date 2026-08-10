import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/debt_repository_impl.dart';
import '../../domain/entities/debt_entity.dart';
import '../../domain/repositories/debt_repository.dart';
import '../../domain/usecases/debt_usecases.dart';
import '../../../../core/services/backup_service.dart';

final debtRepositoryProvider = Provider<DebtRepository>((ref) {
  return DebtRepositoryImpl(ref.watch(databaseProvider));
});

final getCustomerDebtsProvider = Provider<GetCustomerDebts>((ref) {
  return GetCustomerDebts(ref.watch(debtRepositoryProvider));
});

final getPaymentsHistoryProvider = Provider<GetPaymentsHistory>((ref) {
  return GetPaymentsHistory(ref.watch(debtRepositoryProvider));
});

final recordGeneralPaymentProvider = Provider<RecordGeneralPayment>((ref) {
  return RecordGeneralPayment(ref.watch(debtRepositoryProvider));
});

// Stream Providers for reactive UI updates
final customerDebtsStreamProvider = StreamProvider<List<CustomerDebtSummary>>((ref) {
  return ref.watch(getCustomerDebtsProvider).call();
});

final paymentsStreamProvider = StreamProvider<List<PaymentRecord>>((ref) {
  return ref.watch(getPaymentsHistoryProvider).call();
});
