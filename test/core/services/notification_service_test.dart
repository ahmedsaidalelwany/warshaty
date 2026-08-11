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
      expect(debtId, 1000000000 + 123);
      expect(stockId, 2000000000 + 123);
      expect(repairStatusId, 3000000000 + 123);
    });
  });
}
