import 'package:flutter_test/flutter_test.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';

void main() {
  group('RepairStatus', () {
    test('round-trips every status through database representation', () {
      for (final status in RepairStatus.values) {
        expect(
          RepairStatus.fromString(status.toDbString()),
          status,
          reason: 'Failed for $status',
        );
      }
    });

    test('maps unknown database values to pending', () {
      expect(RepairStatus.fromString('unknown'), RepairStatus.pending);
      expect(RepairStatus.fromString(''), RepairStatus.pending);
      expect(RepairStatus.fromString('COMPLETED'), RepairStatus.pending);
    });

    test('terminal states are completed and delivered only', () {
      expect(RepairStatus.pending.isTerminal, isFalse);
      expect(RepairStatus.inProgress.isTerminal, isFalse);
      expect(RepairStatus.completed.isTerminal, isTrue);
      expect(RepairStatus.delivered.isTerminal, isTrue);
    });
  });
}
