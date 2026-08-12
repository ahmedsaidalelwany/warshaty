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
    '''import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';''',
    '''import 'package:warshaty/features/debts/domain/entities/debt_entity.dart';
import 'package:warshaty/features/debts/domain/entities/scheduled_payment_entity.dart';'''
)

# 2. test\features\debts\presentation\cubit\debts_cubit_test.dart
patch_file(
    r'test\features\debts\presentation\cubit\debts_cubit_test.dart',
    '''class FakeGetScheduledPayments implements GetScheduledPayments {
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
}''',
    '''class FakeGetScheduledPayments implements GetScheduledPayments {
  final StreamController<Either<Failure, List<ScheduledPaymentEntity>>> controller = StreamController.broadcast();
  @override
  Stream<Either<Failure, List<ScheduledPaymentEntity>>> call(NoParams params) => controller.stream;
  @override
  get repository => throw UnimplementedError();
}

class FakeDeletePayment implements DeletePayment {
  @override
  Future<Either<Failure, void>> call(int params) async => const Right(null);
  @override
  get repository => throw UnimplementedError();
}

class FakeSchedulePayment implements SchedulePayment {
  @override
  Future<Either<Failure, void>> call(SchedulePaymentParams params) async => const Right(null);
  @override
  get repository => throw UnimplementedError();
}

class FakeConfirmScheduledPayment implements ConfirmScheduledPayment {
  @override
  Future<Either<Failure, void>> call(int params) async => const Right(null);
  @override
  get repository => throw UnimplementedError();
}'''
)

patch_file(
    r'test\features\debts\presentation\cubit\debts_cubit_test.dart',
    '''expect(loaded.scheduledPayments, []);''',
    '''expect(loaded.scheduledPayments, <ScheduledPaymentEntity>[]);'''
)
