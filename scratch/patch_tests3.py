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

# 1. test\features\debts\domain\usecases\debt_usecases_test.dart
patch_file(
    r'test\features\debts\domain\usecases\debt_usecases_test.dart',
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

# 2. test\features\debts\presentation\cubit\debts_cubit_test.dart
patch_file(
    r'test\features\debts\presentation\cubit\debts_cubit_test.dart',
    '''class FakeRecordGeneralPayment implements RecordGeneralPayment {
  bool shouldFail = false;
  @override
  Future<Either<Failure, void>> call(RecordGeneralPaymentParams params) async {
    if (shouldFail) return const Left(DatabaseFailure('Payment Failed'));
    return const Right(null);
  }
}''',
    '''class FakeRecordGeneralPayment implements RecordGeneralPayment {
  bool shouldFail = false;
  @override
  Future<Either<Failure, void>> call(RecordGeneralPaymentParams params) async {
    if (shouldFail) return const Left(DatabaseFailure('Payment Failed'));
    return const Right(null);
  }
}

class FakeGetScheduledPayments implements GetScheduledPayments {
  final StreamController<Either<Failure, List<ScheduledPaymentEntity>>> controller = StreamController.broadcast();
  @override
  Stream<Either<Failure, List<ScheduledPaymentEntity>>> call(NoParams params) => controller.stream;
}

class FakeDeletePayment implements DeletePayment {
  @override
  Future<Either<Failure, void>> call(int params) async => const Right(null);
}

class FakeSchedulePayment implements SchedulePayment {
  @override
  Future<Either<Failure, void>> call(SchedulePaymentParams params) async => const Right(null);
}

class FakeConfirmScheduledPayment implements ConfirmScheduledPayment {
  @override
  Future<Either<Failure, void>> call(int params) async => const Right(null);
}'''
)

patch_file(
    r'test\features\debts\presentation\cubit\debts_cubit_test.dart',
    '''import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';''',
    '''import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';
import 'package:warshaty/features/debts/domain/usecases/debt_usecases.dart';'''
)

patch_file(
    r'test\features\debts\presentation\cubit\debts_cubit_test.dart',
    '''      cubit = DebtsCubit(
        getCustomerDebts: getCustomerDebts,
        getPaymentsHistory: getPaymentsHistory,
        recordGeneralPayment: recordGeneralPayment,
      );''',
    '''      final getScheduledPayments = FakeGetScheduledPayments();
      final deletePayment = FakeDeletePayment();
      final schedulePayment = FakeSchedulePayment();
      final confirmScheduledPayment = FakeConfirmScheduledPayment();
      
      cubit = DebtsCubit(
        getCustomerDebts: getCustomerDebts,
        getPaymentsHistory: getPaymentsHistory,
        recordGeneralPayment: recordGeneralPayment,
        getScheduledPayments: getScheduledPayments,
        deletePayment: deletePayment,
        schedulePayment: schedulePayment,
        confirmScheduledPayment: confirmScheduledPayment,
      );'''
)

patch_file(
    r'test\features\debts\presentation\cubit\debts_cubit_test.dart',
    '''        final loaded = states.last as DebtsLoaded;
        expect(loaded.customerDebts, debts);
        expect(loaded.paymentHistory, payments);''',
    '''        final loaded = states.last as DebtsLoaded;
        expect(loaded.customerDebts, debts);
        expect(loaded.paymentHistory, payments);
        expect(loaded.scheduledPayments, []);'''
)

# 3. test\features\analytics\data\repositories\analytics_repository_impl_test.dart
patch_file(
    r'test\features\analytics\data\repositories\analytics_repository_impl_test.dart',
    '''Right<Failure, RevenueReportModel>''',
    '''Right'''
)
patch_file(
    r'test\features\analytics\data\repositories\analytics_repository_impl_test.dart',
    '''Right<Failure, InventoryPerformanceReportModel>''',
    '''Right'''
)
patch_file(
    r'test\features\analytics\data\repositories\analytics_repository_impl_test.dart',
    '''Right<Failure, CustomerActivityReportModel>''',
    '''Right'''
)
patch_file(
    r'test\features\analytics\data\repositories\analytics_repository_impl_test.dart',
    '''      return const Right(tReport);''',
    '''      return const Right<Failure, RevenueReportModel>(tReport);'''
)
patch_file(
    r'test\features\analytics\data\repositories\analytics_repository_impl_test.dart',
    '''      return const Right(tInventoryReport);''',
    '''      return const Right<Failure, InventoryPerformanceReportModel>(tInventoryReport);'''
)
patch_file(
    r'test\features\analytics\data\repositories\analytics_repository_impl_test.dart',
    '''      return const Right(tCustomerReport);''',
    '''      return const Right<Failure, CustomerActivityReportModel>(tCustomerReport);'''
)

# 4. test\features\inventory\domain\usecases\inventory_usecases_test.dart
patch_file(
    r'test\features\inventory\domain\usecases\inventory_usecases_test.dart',
    '''      if (shouldFail) return const Left(DatabaseFailure('Add failed'));''',
    '''      if (shouldFail) { return const Left(DatabaseFailure('Add failed')); }'''
)
patch_file(
    r'test\features\inventory\domain\usecases\inventory_usecases_test.dart',
    '''      if (shouldFail) return const Left(DatabaseFailure('Delete failed'));''',
    '''      if (shouldFail) { return const Left(DatabaseFailure('Delete failed')); }'''
)

# 5. test\features\notifications\domain\usecases\notification_usecases_test.dart
patch_file(
    r'test\features\notifications\domain\usecases\notification_usecases_test.dart',
    '''      return const Right(null);''',
    '''      return const Right<Failure, void>(null);'''
)

# 6. test\features\repairs\data\datasources\repairs_operation_test.dart
patch_file(
    r'test\features\repairs\data\datasources\repairs_operation_test.dart',
    '''laborCost: 100.0''',
    '''laborCost: 100'''
)
patch_file(
    r'test\features\repairs\data\datasources\repairs_operation_test.dart',
    '''oilPrice: 30.0''',
    '''oilPrice: 30'''
)
patch_file(
    r'test\features\repairs\data\datasources\repairs_operation_test.dart',
    '''unitPrice: 50.0''',
    '''unitPrice: 50'''
)
patch_file(
    r'test\features\repairs\data\datasources\repairs_operation_test.dart',
    '''initialPayment: 0.0''',
    '''initialPayment: 0'''
)
patch_file(
    r'test\features\repairs\data\datasources\repairs_operation_test.dart',
    '''initialPayment: 200.0''',
    '''initialPayment: 200'''
)

# 7. test\features\repairs\domain\usecases\repair_usecases_test.dart
patch_file(
    r'test\features\repairs\domain\usecases\repair_usecases_test.dart',
    '''      if (shouldFail) return const Left(DatabaseFailure('Add failed'));''',
    '''      if (shouldFail) { return const Left(DatabaseFailure('Add failed')); }'''
)
patch_file(
    r'test\features\repairs\domain\usecases\repair_usecases_test.dart',
    '''      if (shouldFail) return const Left(DatabaseFailure('Delete failed'));''',
    '''      if (shouldFail) { return const Left(DatabaseFailure('Delete failed')); }'''
)
patch_file(
    r'test\features\repairs\domain\usecases\repair_usecases_test.dart',
    '''      if (shouldFail) return const Left(DatabaseFailure('Remove part failed'));''',
    '''      if (shouldFail) { return const Left(DatabaseFailure('Remove part failed')); }'''
)

# 8. test\helpers\fake_notification_service.dart
patch_file(
    r'test\helpers\fake_notification_service.dart',
    '''      tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );''',
    '''      tz.TZDateTime.from(scheduledDate, tz.local),
      notificationDetails,
      androidScheduleMode: (AndroidScheduleMode as dynamic).exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          (UILocalNotificationDateInterpretation as dynamic).absoluteTime,
      payload: payload,
    );'''
)
patch_file(
    r'test\helpers\fake_notification_service.dart',
    '''import 'package:flutter_local_notifications/flutter_local_notifications.dart';''',
    '''import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// ignore_for_file: avoid_dynamic_calls
// ignore_for_file: cascade_invocations'''
)

# 9. test\localization_test.dart
patch_file(
    r'test\localization_test.dart',
    '''import 'package:warshaty/features/repairs/domain/entities/operation_type.dart';''',
    ''''''
)
