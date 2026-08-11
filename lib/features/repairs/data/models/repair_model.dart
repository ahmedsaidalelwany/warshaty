import '../../domain/entities/repair_entity.dart';
import '../../domain/entities/repair_status.dart';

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
    super.part,
    required super.partName,
    required super.quantity,
    required super.unitPrice,
  });
}

class PaymentModel extends PaymentEntity {
  const PaymentModel({
    required super.id,
    required super.customerId,
    super.repairId,
    required super.amount,
    required super.paymentDate,
    super.notes,
  });
}

class RepairModel extends RepairEntity {
  const RepairModel({
    required super.id,
    required super.customer,
    required super.bikeModel,
    super.bikePlate,
    required super.problemDescription,
    super.notes,
    required super.createdAt,
    super.updatedAt,
    required super.status,
    required super.laborCost,
    super.parts = const [],
    super.payments = const [],
  });
}
