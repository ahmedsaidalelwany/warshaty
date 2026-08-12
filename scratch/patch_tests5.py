import os

def patch_file(path, old, new):
    if not os.path.exists(path):
        return
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()
    if old in content:
        content = content.replace(old, new)
        with open(path, 'w', encoding='utf-8') as f:
            f.write(content)
        print(f"Patched {path}")

# 1. test\features\dashboard\domain\usecases\dashboard_usecases_test.dart
patch_file(
    r'test\features\dashboard\domain\usecases\dashboard_usecases_test.dart',
    '''import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';''',
    '''import 'package:warshaty/features/debts/domain/repositories/debt_repository.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';'''
)

patch_file(
    r'test\features\dashboard\domain\usecases\dashboard_usecases_test.dart',
    '''  @override
  Future<Either<Failure, List<PaymentRecord>>> getPaymentsByCustomer(
    int customerId,
  ) async {
    return const Right([]);
  }
}''',
    '''  @override
  Future<Either<Failure, List<PaymentRecord>>> getPaymentsByCustomer(
    int customerId,
  ) async {
    return const Right([]);
  }
  
  @override
  Stream<Either<Failure, List<ScheduledPaymentEntity>>> watchScheduledPayments() {
    return Stream.value(const Right([]));
  }
  
  @override
  Future<Either<Failure, List<ScheduledPaymentEntity>>> getScheduledPaymentsByCustomer(int customerId) async {
    return const Right([]);
  }
  
  @override
  Future<Either<Failure, void>> schedulePayment(int customerId, int? repairId, double amount, DateTime dueDate, String? notes) async {
    return const Right(null);
  }
  
  @override
  Future<Either<Failure, void>> confirmScheduledPayment(int scheduledPaymentId) async {
    return const Right(null);
  }
  
  @override
  Future<Either<Failure, void>> deletePayment(int paymentId) async {
    return const Right(null);
  }
}'''
)

# 2. test\features\debts\data\datasources\debts_local_data_source_test.dart
patch_file(
    r'test\features\debts\data\datasources\debts_local_data_source_test.dart',
    '''    late AppDatabase database;''',
    '''    late AppDatabase database;
    late DebtsLocalDataSource dataSource;'''
)
