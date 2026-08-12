import 'package:drift/drift.dart';
import 'package:warshaty/core/database/tables/repairs.dart';

@TableIndex(name: 'idx_repair_parts_repair', columns: {#repairId})
@TableIndex(name: 'idx_repair_parts_part', columns: {#partId})
class RepairParts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get repairId =>
      integer().references(Repairs, #id, onDelete: KeyAction.cascade)();
  IntColumn get partId => integer().nullable()();
  TextColumn get partName => text()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  RealColumn get unitPrice => real().withDefault(const Constant(0))();
  RealColumn get totalPrice => real().withDefault(const Constant(0))();
}
