import 'package:warshaty/features/repairs/domain/entities/repair_status.dart';
import 'package:warshaty/features/repairs/domain/entities/operation_type.dart';

/// Localized aggregate for Customer info needed in a Repair context.
class RepairCustomerInfo {
  const RepairCustomerInfo({
    required this.id,
    required this.name,
    required this.phone,
  });
  final int id;
  final String name;
  final String phone;
}

/// Localized aggregate for Inventory Part info needed in a Repair context.
class RepairPartInfo {
  const RepairPartInfo({required this.id, required this.name, this.partNumber});
  final int id;
  final String name;
  final String? partNumber;
}

/// Represents a part used in a repair work order.
class RepairPartEntity {
  const RepairPartEntity({
    required this.id,
    required this.repairId,
    required this.partName,
    required this.quantity,
    required this.unitPrice,
    this.part,
  });
  final int id;
  final int repairId;
  final RepairPartInfo?
  part; // Nullable if the part was deleted from inventory but history is kept
  final String partName; // Kept in case the part is deleted
  final int quantity;
  final double unitPrice;

  double get totalPrice => quantity * unitPrice;
}

/// Represents a payment made against a repair or customer debt.
class PaymentEntity {
  const PaymentEntity({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.paymentDate,
    this.repairId,
    this.notes,
  });
  final int id;
  final int customerId;
  final int? repairId;
  final double amount;
  final DateTime paymentDate;
  final String? notes;
}

/// The main Repair aggregate root entity.
class RepairEntity {
  // Only payments specifically linked to this repair

  const RepairEntity({
    required this.id,
    required this.customer,
    required this.bikeModel,
    required this.problemDescription,
    required this.createdAt,
    required this.status,
    required this.laborCost,
    this.operationType = OperationType.maintenance,
    this.bikePlate,
    this.oilType,
    this.oilQuantity,
    this.oilPrice,
    this.notes,
    this.updatedAt,
    this.dueDate,
    this.parts = const [],
    this.payments = const [],
  });
  final int id;
  final OperationType operationType;
  final String? oilType;
  final double? oilQuantity;
  final double? oilPrice;
  final RepairCustomerInfo customer;
  final String bikeModel;
  final String? bikePlate;
  final String problemDescription;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? dueDate;
  final RepairStatus status;
  final double laborCost;

  final List<RepairPartEntity> parts;
  final List<PaymentEntity> payments;

  /// Total cost of all parts used.
  double get partsCost =>
      parts.fold<double>(0, (sum, part) => sum + part.totalPrice);

  /// Total cost of the repair (labor + parts).
  double get oilCost => (oilQuantity ?? 0) * (oilPrice ?? 0);

  /// Total cost of the repair (labor + parts + oil).
  double get totalCost => laborCost + partsCost + oilCost;

  /// Total amount paid specifically for this repair.
  double get paidAmount =>
      payments.fold<double>(0, (sum, payment) => sum + payment.amount);

  /// Remaining amount to be paid for this repair.
  double get remainingAmount => totalCost - paidAmount;
}

/// Input parameters for creating/updating a repair.
class RepairParams {
  const RepairParams({
    required this.customerId,
    required this.bikeModel,
    required this.problemDescription,
    required this.laborCost,
    required this.status,
    this.operationType = OperationType.maintenance,
    this.bikePlate,
    this.oilType,
    this.oilQuantity,
    this.oilPrice,
    this.createdAt,
    this.updatedAt,
    this.dueDate,
    this.notes,
  });
  final OperationType operationType;
  final int customerId;
  final String? oilType;
  final double? oilQuantity;
  final double? oilPrice;
  final String bikeModel;
  final String? bikePlate;
  final String problemDescription;
  final double laborCost;
  final RepairStatus status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? dueDate;
  final String? notes;
}

class AddRepairPartParams {
  const AddRepairPartParams({
    required this.repairId,
    required this.partId,
    required this.quantity,
    required this.unitPrice,
  });
  final int repairId;
  final int partId;
  final int quantity;
  final double unitPrice;
}
