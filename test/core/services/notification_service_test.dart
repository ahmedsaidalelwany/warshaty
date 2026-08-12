import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/services/notification_service.dart';
import 'package:warshaty/core/services/storage_service.dart';
import 'package:warshaty/core/database/app_database.dart';
import 'package:flutter/material.dart';

class MockStorageService implements StorageService {
  @override
  String get locale => 'en';
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockAppDatabase extends AppDatabase {
  // It's abstract? No, it's a Drift database.
  // Wait, drift databases are hard to mock if they use real connection.
  // But we don't need to call any db methods for the deterministic IDs test.
  // Let's just create a dummy one or null?
  // No, we can just pass null for both since we only test pure functions.
}

void main() {
  group('NotificationServiceImpl deterministic IDs', () {
    test('generate collision-free IDs across different notification types', () {
      // Just pass null since getDebtId, getStockId, etc. do not use storage or db
      // To bypass type system in test, we can cast null
      final service = NotificationServiceImpl(
        MockStorageService(),
        MockAppDatabase(),
      );

      const repairId = 123;
      const itemId = 123;

      final debtId = service.getDebtId(repairId);
      final stockId = service.getStockId(itemId);
      final repairStatusId = service.getRepairId(repairId);

      // Verify they are different even with same entity IDs
      expect(debtId, isNot(equals(stockId)));
      expect(debtId, isNot(equals(repairStatusId)));
      expect(stockId, isNot(equals(repairStatusId)));

      // Verify the offsets are correctly applied
      expect(debtId, 100000000 + 123);
      expect(stockId, 200000000 + 123);
      expect(repairStatusId, 300000000 + 123);

      const max32BitSigned = 2147483647;
      const maxRepairId = 99999999;
      final maxRepairStatusId = service.getRepairId(maxRepairId);

      expect(maxRepairStatusId, lessThanOrEqualTo(max32BitSigned));
      expect(maxRepairStatusId, 399999999);
    });
  });
}
