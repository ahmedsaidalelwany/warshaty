import 'repair_status.dart';

/// Localized aggregate for Customer info needed in a Repair context.
class RepairCustomerInfo {
  final int id;
  final String name;
  final String phone;

  const RepairCustomerInfo({
    required this.id,
    required this.name,
    required this.phone,
  });
}

/// Localized aggregate for Inventory Part info needed in a Repair context.
class RepairPartInfo {
  final int id;
  final String name;
  final String? partNumber;

  const RepairPartInfo({
    required this.id,
    required this.name,
    this.partNumber,
  });
}

/// Represents a part used in a repair work order.
class RepairPartEntity {
  final int id;
  final int repairId;
  final RepairPartInfo? part; // Nullable if the part was deleted from inventory but history is kept
  final String partName; // Kept in case the part is deleted
  final int quantity;
  final double unitPrice;

  const RepairPartEntity({
    required this.id,
    required this.repairId,
    this.part,
    required this.partName,
    required this.quantity,
    required this.unitPrice,
  });

  double get totalPrice => quantity * unitPrice;
}

/// Represents a payment made against a repair or customer debt.
class PaymentEntity {
  final int id;
  final int customerId;
  final int? repairId;
  final double amount;
  final DateTime paymentDate;
  final String? notes;

  const PaymentEntity({
    required this.id,
    required this.customerId,
    this.repairId,
    required this.amount,
    required this.paymentDate,
    this.notes,
  });
}

/// The main Repair aggregate root entity.
class RepairEntity {
  final int id;
  final RepairCustomerInfo customer;
  final String bikeModel;
  final String? bikePlate;
  final String problemDescription;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final RepairStatus status;
  final double laborCost;
  
  final List<RepairPartEntity> parts;
  final List<PaymentEntity> payments; // Only payments specifically linked to this repair

  const RepairEntity({
    required this.id,
    required this.customer,
    required this.bikeModel,
    this.bikePlate,
    required this.problemDescription,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    required this.status,
    required this.laborCost,
    this.parts = const [],
    this.payments = const [],
  });

  /// Total cost of all parts used.
  double get partsCost => parts.fold(0.0, (sum, part) => sum + part.totalPrice);

  /// Total cost of the repair (labor + parts).
  double get totalCost => laborCost + partsCost;

  /// Total amount paid specifically for this repair.
  double get paidAmount => payments.fold(0.0, (sum, payment) => sum + payment.amount);

  /// Remaining amount to be paid for this repair.
  double get remainingAmount => totalCost - paidAmount;
}

/// Input parameters for creating/updating a repair.
class RepairParams {
  final int customerId;
  final String bikeModel;
  final String? bikePlate;
  final String problemDescription;
  final double laborCost;
  final RepairStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? notes;

  const RepairParams({
    required this.customerId,
    required this.bikeModel,
    this.bikePlate,
    required this.problemDescription,
    required this.laborCost,
    required this.status,
    this.createdAt,
    this.updatedAt,
    this.notes,
  });
}

class AddRepairPartParams {
  final int repairId;
  final int partId;
  final int quantity;
  final double unitPrice;
  const AddRepairPartParams({
    required this.repairId, 
    required this.partId, 
    required this.quantity, 
    required this.unitPrice,
  });
}
