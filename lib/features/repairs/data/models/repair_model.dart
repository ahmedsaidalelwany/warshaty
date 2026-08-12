import 'package:warshaty/features/repairs/domain/entities/operation_type.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_entity.dart';
import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';

class RepairCustomerInfoModel extends RepairCustomerInfo {
  const RepairCustomerInfoModel({
    required super.id,
    required super.name,
    required super.phone,
  });
}

class RepairPartInfoModel extends RepairPartInfo {
  const RepairPartInfoModel({
    required super.id,
    required super.name,
    super.partNumber,
  });
}

class RepairPartModel extends RepairPartEntity {
  const RepairPartModel({
    required super.id,
    required super.repairId,
    required super.partName,
    required super.quantity,
    required super.unitPrice,
    super.part,
  });
}

class PaymentModel extends PaymentEntity {
  const PaymentModel({
    required super.id,
    required super.customerId,
    required super.amount,
    required super.paymentDate,
    super.repairId,
    super.notes,
  });
}

class RepairModel extends RepairEntity {
  const RepairModel({
    required super.id,
    required super.customer,
    required super.bikeModel,
    required super.problemDescription,
    required super.createdAt,
    required super.status,
    required super.laborCost,
    super.operationType = OperationType.maintenance,
    super.oilType,
    super.oilQuantity,
    super.oilPrice,
    super.bikePlate,
    super.notes,
    super.updatedAt,
    super.dueDate,
    super.parts = const [],
    super.payments = const [],
  });
}
