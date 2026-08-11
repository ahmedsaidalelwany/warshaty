import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/core/services/notification_service.dart';

void main() {
  group('NotificationServiceImpl deterministic IDs', () {
    test('generate collision-free IDs across different notification types', () {
      final service = NotificationServiceImpl();

      final repairId = 123;
      final itemId = 123;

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

      // Verify that representative maximum IDs remain within the 32-bit signed integer supported range
      // 32-bit signed integer max is 2,147,483,647.
      const int max32BitSigned = 2147483647;
      final maxRepairId = 99999999; // Assume ~100M repairs max
      final maxRepairStatusId = service.getRepairId(maxRepairId);
      
      expect(maxRepairStatusId, lessThanOrEqualTo(max32BitSigned));
      expect(maxRepairStatusId, 399999999);
    });
  });
}
